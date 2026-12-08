module ElmApi.Canonical exposing
    ( Expr(..), LetBinding(..), Pattern(..), Literal(..), Name(..)
    , Scope, scope, function
    )

{-| Expressions and patterns in a canonical form, which does not depend on how
the code is written. Two expressions that are the same program by the rules
below give the same value, so `==` compares them.

  - names of modules are resolved through the imports: `Decode.string` and
    `Json.Decode.string` are the same `Global`;
  - local variables (arguments, `let` and `case` bindings) become `Local n`,
    numbered in the order they are bound, so their names do not matter;
  - parentheses go away;
  - `x |> f` and `f <| x` become the application `f x`, and nested applications
    are flattened: `(f a) b` is `f a b`;
  - the arguments of a function become a lambda, and nested lambdas are merged:
    `f x = …`, `f = \x -> …` and `f = \x -> \y -> …` with `f x y = …` agree;
  - the fields of records are sorted;
  - literals compare by value: `0x10` is `16`, `-1` is the integer -1;
  - access to a field is the application of its accessor: `r.f` is `.f r`, and
    an accessor alone is its lambda: `.f` is `\x -> x.f`;
  - a composition is a lambda: `f >> g` and `g << f` are `\x -> g (f x)`;
  - `Basics.identity x` is `x`.

Everything else stays: the order of `case` branches and `let` declarations,
`\x -> f x` against `f`.

@docs Expr, LetBinding, Pattern, Literal, Name
@docs Scope, scope, function

-}

import Dict exposing (Dict)
import Elm.Syntax.Expression as Expression exposing (Expression(..), LetDeclaration(..))
import Elm.Syntax.ModuleName exposing (ModuleName)
import Elm.Syntax.Node as Node exposing (Node)
import Elm.Syntax.Pattern as Pattern
import ElmApi.Resolve as Resolve


{-| A canonical expression.
-}
type Expr
    = Ref Name
    | Apply Expr (List Expr)
    | Operator String Expr Expr
    | OperatorFunction String
    | If Expr Expr Expr
    | Negate Expr
    | Lit Literal
    | Tuple (List Expr)
    | ListOf (List Expr)
    | Record (List ( String, Expr ))
    | Update Name (List ( String, Expr ))
    | Accessor String
    | Lambda (List Pattern) Expr
    | Let (List LetBinding) Expr
    | Case Expr (List ( Pattern, Expr ))
    | Glsl String


{-| A binding of a `let`: a function, with its arguments already turned into a
lambda, or a destructuring.
-}
type LetBinding
    = LetValue Int Expr
    | LetPattern Pattern Expr


{-| A name: a local variable, by the order it was bound in, a value of a module,
or a name that the file does not let us resolve, kept as written.
-}
type Name
    = Local Int
    | Global ( ModuleName, String )
    | Unresolved ( ModuleName, String )


{-| A canonical pattern. The variables it binds are numbered like `Local`.
-}
type Pattern
    = PAny
    | PVar Int
    | PLit Literal
    | PTuple (List Pattern)
    | PRecord (List ( String, Int ))
    | PCons Pattern Pattern
    | PList (List Pattern)
    | PConstructor Name (List Pattern)
    | PAs Pattern Int


{-| A literal, by value.
-}
type Literal
    = LUnit
    | LInt Int
    | LFloat Float
    | LString String
    | LChar Char


{-| The names that a piece of code can see: the context of its file, and the
local variables bound so far, with the number of the next one.
-}
type Scope
    = Scope
        { context : Resolve.Context
        , locals : Dict String Int
        , next : Int
        }


{-| The scope at the top of a file: no local variables yet.
-}
scope : Resolve.Context -> Scope
scope context =
    Scope { context = context, locals = Dict.empty, next = 0 }


{-| A top-level function: its arguments and its body, as one expression.
-}
function : Scope -> List (Node Pattern.Pattern) -> Node Expression -> Expr
function scope_ arguments body =
    lambda scope_ arguments body



-- BINDING


{-| Takes the next number for a variable that the code does not name, such as
the variable of the lambda of a composition.
-}
fresh : Scope -> ( Int, Scope )
fresh (Scope s) =
    ( s.next, Scope { s | next = s.next + 1 } )


{-| Binds a variable name to the next number.
-}
bind : String -> Scope -> ( Int, Scope )
bind name (Scope s) =
    ( s.next, Scope { s | locals = Dict.insert name s.next s.locals, next = s.next + 1 } )


{-| The canonical patterns, and the scope with the variables they bind.
-}
patterns : Scope -> List (Node Pattern.Pattern) -> ( List Pattern, Scope )
patterns scope_ nodes =
    List.foldl
        (\node ( done, current ) ->
            let
                ( canonicalPattern, next ) =
                    pattern current (Node.value node)
            in
            ( done ++ [ canonicalPattern ], next )
        )
        ( [], scope_ )
        nodes


pattern : Scope -> Pattern.Pattern -> ( Pattern, Scope )
pattern scope_ node =
    case node of
        Pattern.AllPattern ->
            ( PAny, scope_ )

        Pattern.VarPattern name ->
            Tuple.mapFirst PVar (bind name scope_)

        Pattern.ParenthesizedPattern inner ->
            pattern scope_ (Node.value inner)

        Pattern.TuplePattern items ->
            Tuple.mapFirst PTuple (patterns scope_ items)

        Pattern.ListPattern items ->
            Tuple.mapFirst PList (patterns scope_ items)

        Pattern.UnConsPattern head tail ->
            case patterns scope_ [ head, tail ] of
                ( [ h, t ], next ) ->
                    ( PCons h t, next )

                ( _, next ) ->
                    ( PAny, next )

        Pattern.RecordPattern fields ->
            recordPattern scope_ (List.map Node.value fields)

        Pattern.NamedPattern { moduleName, name } arguments ->
            patterns scope_ arguments
                |> Tuple.mapFirst (global scope_ ( moduleName, name ) |> PConstructor)

        Pattern.AsPattern inner name ->
            let
                ( innerPattern, next ) =
                    pattern scope_ (Node.value inner)
            in
            bind (Node.value name) next
                |> Tuple.mapFirst (PAs innerPattern)

        _ ->
            ( PLit (literalPattern node), scope_ )


{-| A record pattern binds its fields by their names, which are also the names
of the fields, so the fields are sorted before they are numbered.
-}
recordPattern : Scope -> List String -> ( Pattern, Scope )
recordPattern scope_ fields =
    List.foldl
        (\field ( done, current ) ->
            let
                ( index, next ) =
                    bind field current
            in
            ( done ++ [ ( field, index ) ], next )
        )
        ( [], scope_ )
        (List.sort fields)
        |> Tuple.mapFirst PRecord


literalPattern : Pattern.Pattern -> Literal
literalPattern node =
    case node of
        Pattern.CharPattern char ->
            LChar char

        Pattern.StringPattern string ->
            LString string

        Pattern.IntPattern int ->
            LInt int

        Pattern.HexPattern int ->
            LInt int

        Pattern.FloatPattern float ->
            LFloat float

        _ ->
            LUnit



-- NAMES


{-| A name of a module value or constructor.
-}
global : Scope -> ( ModuleName, String ) -> Name
global (Scope s) written =
    case Resolve.valueName s.context written of
        Ok resolved ->
            Global resolved

        Err _ ->
            Unresolved written


{-| A name as written in an expression: a local variable when the scope has it.
-}
reference : Scope -> ( ModuleName, String ) -> Name
reference ((Scope s) as scope_) ( qualifier, name ) =
    case ( qualifier, Dict.get name s.locals ) of
        ( [], Just index ) ->
            Local index

        _ ->
            global scope_ ( qualifier, name )



-- EXPRESSIONS


expression : Scope -> Node Expression -> Expr
expression scope_ node =
    case Node.value node of
        Application (head :: arguments) ->
            List.map (expression scope_) arguments
                |> apply (expression scope_ head)

        OperatorApplication operator _ left right ->
            operatorApplication scope_ operator left right

        FunctionOrValue qualifier name ->
            Ref (reference scope_ ( qualifier, name ))

        ParenthesizedExpression inner ->
            expression scope_ inner

        IfBlock condition whenTrue whenFalse ->
            If (expression scope_ condition) (expression scope_ whenTrue) (expression scope_ whenFalse)

        Negation inner ->
            negate_ (expression scope_ inner)

        TupledExpression items ->
            List.map (expression scope_) items |> Tuple

        ListExpr items ->
            List.map (expression scope_) items |> ListOf

        RecordExpr setters ->
            Record (recordFields scope_ setters)

        RecordUpdateExpression name setters ->
            Update (reference scope_ ( [], Node.value name )) (recordFields scope_ setters)

        RecordAccess record field ->
            apply (Accessor (Node.value field)) [ expression scope_ record ]

        RecordAccessFunction field ->
            accessorFunction scope_ (String.replace "." "" field)

        LambdaExpression block ->
            lambda scope_ block.args block.expression

        LetExpression block ->
            letBlock scope_ block

        CaseExpression block ->
            List.map (branch scope_) block.cases
                |> Case (expression scope_ block.expression)

        other ->
            simple other


{-| The expressions that do not contain other expressions.
-}
simple : Expression -> Expr
simple node =
    case node of
        PrefixOperator operator ->
            OperatorFunction operator

        Expression.Operator operator ->
            OperatorFunction operator

        GLSLExpression code ->
            Glsl code

        _ ->
            Lit (literal node)


literal : Expression -> Literal
literal node =
    case node of
        Integer int ->
            LInt int

        Hex int ->
            LInt int

        Floatable float ->
            LFloat float

        Literal string ->
            LString string

        CharLiteral char ->
            LChar char

        _ ->
            LUnit


{-| `-1` is the integer -1, so that it equals the literal of another way of
writing it.
-}
negate_ : Expr -> Expr
negate_ inner =
    case inner of
        Lit (LInt int) ->
            Lit (LInt -int)

        Lit (LFloat float) ->
            Lit (LFloat -float)

        _ ->
            Negate inner


{-| An application, flattened: the head of an application is never itself an
application. `Basics.identity x` is `x`.
-}
apply : Expr -> List Expr -> Expr
apply head arguments =
    case ( head, arguments ) of
        ( _, [] ) ->
            head

        ( Apply innerHead innerArguments, _ ) ->
            Apply innerHead (innerArguments ++ arguments)

        ( Ref (Global ( [ "Basics" ], "identity" )), argument :: rest ) ->
            apply argument rest

        ( Lambda [ PVar variable ] (Apply (Accessor field) [ Ref (Local bound) ]), argument :: rest ) ->
            if variable == bound then
                apply (Apply (Accessor field) [ argument ]) rest

            else
                Apply head arguments

        _ ->
            Apply head arguments


{-| `x |> f` and `f <| x` are the application `f x`. `f >> g` and `g << f` are
the lambda `\x -> g (f x)`.
-}
operatorApplication : Scope -> String -> Node Expression -> Node Expression -> Expr
operatorApplication scope_ operator left right =
    case operator of
        "|>" ->
            apply (expression scope_ right) [ expression scope_ left ]

        "<|" ->
            apply (expression scope_ left) [ expression scope_ right ]

        ">>" ->
            composition scope_ (compositionChain (Node.value left) ++ compositionChain (Node.value right))

        "<<" ->
            composition scope_ (compositionChain (Node.value right) ++ compositionChain (Node.value left))

        _ ->
            Operator operator (expression scope_ left) (expression scope_ right)


{-| An accessor alone, such as `.name`, is the lambda `\x -> x.name`, whose
variable takes the next number of the scope. Applied, it is the access again:
`.name r` is `r.name`.
-}
accessorFunction : Scope -> String -> Expr
accessorFunction (Scope s) field =
    Lambda [ PVar s.next ] (Apply (Accessor field) [ Ref (Local s.next) ])


{-| The functions of a chain of compositions, in the order they apply.
Composition is associative, so the way the chain nests does not matter:
`f >> g >> h`, `(f >> g) >> h` and `h << g << f` give `[ f, g, h ]`.
-}
compositionChain : Expression -> List (Node Expression)
compositionChain node =
    case node of
        OperatorApplication ">>" _ left right ->
            compositionChain (Node.value left) ++ compositionChain (Node.value right)

        OperatorApplication "<<" _ left right ->
            compositionChain (Node.value right) ++ compositionChain (Node.value left)

        ParenthesizedExpression inner ->
            compositionChain (Node.value inner)

        _ ->
            [ Node.empty node ]


{-| The lambda that applies the functions one after the other. Its variable
takes the next number of the scope, and the functions are read after it, as in
a lambda written in its place: a lambda among them takes the number after.
-}
composition : Scope -> List (Node Expression) -> Expr
composition scope_ functions =
    let
        ( variable, inner ) =
            fresh scope_
    in
    functions
        |> List.foldl (\function_ applied -> apply (expression inner function_) [ applied ]) (Ref (Local variable))
        |> Lambda [ PVar variable ]


recordFields : Scope -> List (Node Expression.RecordSetter) -> List ( String, Expr )
recordFields scope_ setters =
    setters
        |> List.map (Node.value >> (\( name, value ) -> ( Node.value name, expression scope_ value )))
        |> List.sortBy Tuple.first


{-| A lambda, merged with the lambdas directly in its body: `\x -> \y -> e` is
`\x y -> e`.
-}
lambda : Scope -> List (Node Pattern.Pattern) -> Node Expression -> Expr
lambda scope_ arguments body =
    let
        ( canonicalArguments, inner ) =
            patterns scope_ arguments
    in
    case ( canonicalArguments, expression inner body ) of
        ( [], canonicalBody ) ->
            canonicalBody

        ( _, Lambda more innerBody ) ->
            Lambda (canonicalArguments ++ more) innerBody

        ( _, canonicalBody ) ->
            Lambda canonicalArguments canonicalBody


branch : Scope -> ( Node Pattern.Pattern, Node Expression ) -> ( Pattern, Expr )
branch scope_ ( casePattern, body ) =
    let
        ( canonicalPattern, inner ) =
            pattern scope_ (Node.value casePattern)
    in
    ( canonicalPattern, expression inner body )


{-| A `let` binds the names of its functions first, since they can refer to each
other, then the variables of its destructurings, in order.
-}
letBlock : Scope -> Expression.LetBlock -> Expr
letBlock scope_ block =
    let
        withFunctions : Scope
        withFunctions =
            block.declarations
                |> List.filterMap (Node.value >> letFunctionName)
                |> List.foldl (\name -> bind name >> Tuple.second) scope_

        ( bindings, inner ) =
            List.foldl
                (\declaration ( done, current ) ->
                    Node.value declaration
                        |> letBinding withFunctions current
                        |> Tuple.mapFirst (\binding -> done ++ [ binding ])
                )
                ( [], withFunctions )
                block.declarations
    in
    Let bindings (expression inner block.expression)


letFunctionName : LetDeclaration -> Maybe String
letFunctionName letDeclaration =
    case letDeclaration of
        LetFunction { declaration } ->
            declaration |> Node.value |> .name |> Node.value |> Just

        LetDestructuring _ _ ->
            Nothing


{-| One binding of a `let`. A function sees the names of all the functions of
the block; a destructuring adds its variables to the scope of what follows.
-}
letBinding : Scope -> Scope -> LetDeclaration -> ( LetBinding, Scope )
letBinding withFunctions current letDeclaration =
    case letDeclaration of
        LetFunction { declaration } ->
            let
                implementation : Expression.FunctionImplementation
                implementation =
                    Node.value declaration

                index : Int
                index =
                    case reference current ( [], Node.value implementation.name ) of
                        Local n ->
                            n

                        _ ->
                            -1
            in
            ( LetValue index (lambda current implementation.arguments implementation.expression), current )

        LetDestructuring destructured value ->
            let
                ( canonicalPattern, next ) =
                    pattern current (Node.value destructured)
            in
            ( LetPattern canonicalPattern (expression withFunctions value), next )
