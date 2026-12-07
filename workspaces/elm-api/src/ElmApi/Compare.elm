module ElmApi.Compare exposing
    ( Options, Documentation(..)
    , sameModule, sameFiles, knownTypesOf
    )

{-| Tells whether two versions of Elm code are the same program, whatever their
formatting, imports, names of local variables and other differences that
`ElmApi.Canonical` lists.

Two modules are the same when they have the same name, expose the same names,
have the same documentation (with spaces and line breaks ignored), and declare
the same values and types: same annotation, same body, same documentation.

When they differ, the result says where: the module, the declaration, and the
smallest part of the code that differs, in both versions.

@docs Options, Documentation
@docs sameModule, sameFiles, knownTypesOf

-}

import Dict exposing (Dict)
import Elm.Parser
import Elm.Processing
import Elm.Syntax.Declaration exposing (Declaration(..))
import Elm.Syntax.Exposing exposing (Exposing(..), TopLevelExpose(..))
import Elm.Syntax.File exposing (File)
import Elm.Syntax.Module as Module
import Elm.Syntax.ModuleName exposing (ModuleName)
import Elm.Syntax.Node as Node exposing (Node)
import ElmApi
import ElmApi.Canonical as Canonical exposing (Expr(..), LetBinding(..), Literal(..), Name(..), Pattern(..))
import ElmApi.Resolve as Resolve


{-| How to compare:

  - `knownTypes`: the custom types of the modules that the code imports, such as
    those of a library, so that their constructors resolve (see `knownTypesOf`);
  - `documentation`: whether documentation comments count.

-}
type alias Options =
    { knownTypes : Resolve.KnownTypes
    , documentation : Documentation
    }


{-| `CompareDocumentation` compares documentation comments with spaces and line
breaks ignored. `IgnoreDocumentation` leaves them out: elm-format rewrites the
Markdown of documentation (it escapes `_`, puts URLs in `< >`, turns some
brackets into links), so formatted and unformatted code differ there.
`IgnoreModuleDocumentation` compares the documentation of declarations, and
leaves out the documentation of the module: elm-codegen always writes one, with
the `@docs` of what the module exposes.
-}
type Documentation
    = CompareDocumentation
    | IgnoreDocumentation
    | IgnoreModuleDocumentation


{-| A module in canonical form.
-}
type alias CanonicalModule =
    { name : ModuleName
    , exposed : List String
    , documentation : List String
    , declarations : Dict String CanonicalDeclaration
    }


{-| A declaration in canonical form. Types are compared through the text of
`ElmApi`, values through their annotation and their body.
-}
type alias CanonicalDeclaration =
    { documentation : Maybe String
    , signature : Maybe String
    , body : Maybe Expr
    }


{-| Compares two versions of one module, given as text. `Ok ()` when they are
the same program, otherwise a description of the first difference.
-}
sameModule : Options -> String -> String -> Result String ()
sameModule options expected actual =
    Result.map2 Tuple.pair
        (parse options expected |> Result.mapError ((++) "The expected code: "))
        (parse options actual |> Result.mapError ((++) "The actual code: "))
        |> Result.andThen (\( e, a ) -> moduleDifference e a |> Maybe.map Err |> Maybe.withDefault (Ok ()))


{-| Compares two sets of files, matched by the names of their modules. Each
error is a module that is missing, extra, or different.
-}
sameFiles : Options -> List String -> List String -> List String
sameFiles options expected actual =
    let
        byName : List String -> Result String (Dict String CanonicalModule)
        byName sources =
            sources
                |> List.map (parse options)
                |> List.foldr (Result.map2 (::)) (Ok [])
                |> Result.map (List.map (\m -> ( String.join "." m.name, m )) >> Dict.fromList)
    in
    case Result.map2 Tuple.pair (byName expected) (byName actual) of
        Err error ->
            [ error ]

        Ok ( expectedModules, actualModules ) ->
            Dict.merge
                (\name _ -> (::) ("The module " ++ name ++ " is missing."))
                (\_ e a -> moduleDifference e a |> Maybe.map List.singleton |> Maybe.withDefault [] |> (++))
                (\name _ -> (::) ("The module " ++ name ++ " is extra."))
                expectedModules
                actualModules
                []


{-| The custom types of a set of modules, with their constructors, so that a
file that imports one of them with `(..)` can use its constructors by name.
-}
knownTypesOf : List String -> Resolve.KnownTypes
knownTypesOf sources =
    List.filterMap (Result.toMaybe << parseFile) sources
        |> List.map
            (\file ->
                ( Module.moduleName (Node.value file.moduleDefinition)
                , List.filterMap customType file.declarations
                )
            )


customType : Node Declaration -> Maybe ( String, List String )
customType declaration =
    case Node.value declaration of
        CustomTypeDeclaration custom ->
            Just ( Node.value custom.name, List.map (Node.value >> .name >> Node.value) custom.constructors )

        _ ->
            Nothing



-- CANONICAL MODULES


parseFile : String -> Result String File
parseFile source =
    Elm.Parser.parse source
        |> Result.map (Elm.Processing.process Elm.Processing.init)
        |> Result.mapError (\_ -> "it is not valid Elm.")


parse : Options -> String -> Result String CanonicalModule
parse options source =
    parseFile source
        |> Result.map
            (\file ->
                let
                    context : Resolve.Context
                    context =
                        Resolve.context options.knownTypes file

                    name : ModuleName
                    name =
                        Module.moduleName (Node.value file.moduleDefinition)
                in
                { name = name
                , exposed = exposedNames file
                , documentation =
                    file.comments
                        |> List.map Node.value
                        |> List.filter (String.startsWith "{-|")
                        |> List.map normalizeText
                        |> keepDocumentation options.documentation
                , declarations =
                    file.declarations
                        |> List.filterMap (Node.value >> canonicalDeclaration context name)
                        |> List.map (Tuple.mapSecond (keepDeclarationDocumentation options.documentation))
                        |> Dict.fromList
                }
            )


{-| The names that a module exposes, with `(..)` after a custom type whose
constructors it exposes. `exposing (..)` gives the names of every declaration.
-}
exposedNames : File -> List String
exposedNames file =
    case Module.exposingList (Node.value file.moduleDefinition) of
        All _ ->
            List.filterMap (Node.value >> exposedByAll) file.declarations |> List.sort

        Explicit items ->
            List.filterMap (Node.value >> exposedItem) items |> List.sort


exposedByAll : Declaration -> Maybe String
exposedByAll node =
    case node of
        FunctionDeclaration function ->
            function.declaration |> Node.value |> .name |> Node.value |> Just

        AliasDeclaration alias ->
            Just (Node.value alias.name)

        CustomTypeDeclaration custom ->
            Just (Node.value custom.name ++ "(..)")

        PortDeclaration signature ->
            Just (Node.value signature.name)

        _ ->
            Nothing


exposedItem : TopLevelExpose -> Maybe String
exposedItem item =
    case item of
        FunctionExpose name ->
            Just name

        TypeOrAliasExpose name ->
            Just name

        TypeExpose { name, open } ->
            Just (name ++ Maybe.withDefault "" (Maybe.map (\_ -> "(..)") open))

        InfixExpose _ ->
            Nothing


canonicalDeclaration : Resolve.Context -> ModuleName -> Declaration -> Maybe ( String, CanonicalDeclaration )
canonicalDeclaration context moduleName node =
    case node of
        FunctionDeclaration function ->
            let
                implementation =
                    Node.value function.declaration
            in
            Just
                ( Node.value implementation.name
                , { documentation = declarationDocumentation function.documentation
                  , signature = Result.toMaybe (ElmApi.declarationText context moduleName node) |> Maybe.map String.concat
                  , body = Canonical.function (Canonical.scope context) implementation.arguments implementation.expression |> Just
                  }
                )

        AliasDeclaration alias ->
            Just ( Node.value alias.name, typeDeclaration context moduleName node alias.documentation )

        CustomTypeDeclaration custom ->
            Just ( Node.value custom.name, typeDeclaration context moduleName node custom.documentation )

        PortDeclaration signature ->
            Just ( Node.value signature.name, typeDeclaration context moduleName node Nothing )

        _ ->
            Nothing


typeDeclaration : Resolve.Context -> ModuleName -> Declaration -> Maybe (Node String) -> CanonicalDeclaration
typeDeclaration context moduleName node documentation =
    { documentation = declarationDocumentation documentation
    , signature =
        case ElmApi.declarationText context moduleName node of
            Ok lines ->
                Just (String.concat lines)

            Err error ->
                Just ("(" ++ error ++ ")")
    , body = Nothing
    }


keepDocumentation : Documentation -> List String -> List String
keepDocumentation documentation comments =
    case documentation of
        CompareDocumentation ->
            comments

        IgnoreDocumentation ->
            []

        IgnoreModuleDocumentation ->
            []


keepDeclarationDocumentation : Documentation -> CanonicalDeclaration -> CanonicalDeclaration
keepDeclarationDocumentation documentation declaration =
    case documentation of
        CompareDocumentation ->
            declaration

        IgnoreDocumentation ->
            { declaration | documentation = Nothing }

        IgnoreModuleDocumentation ->
            declaration


{-| The documentation comment of a declaration, with spaces and line breaks
ignored. A comment with no text is no documentation: elm-codegen leaves it out.
-}
declarationDocumentation : Maybe (Node String) -> Maybe String
declarationDocumentation =
    Maybe.map (Node.value >> normalizeText)
        >> Maybe.andThen
            (\text ->
                if text == emptyComment then
                    Nothing

                else
                    Just text
            )


emptyComment : String
emptyComment =
    String.concat [ "{", "-| -", "}" ]


{-| Text with spaces and line breaks ignored.
-}
normalizeText : String -> String
normalizeText =
    String.words >> String.join " "



-- DIFFERENCES


moduleDifference : CanonicalModule -> CanonicalModule -> Maybe String
moduleDifference expected actual =
    let
        name : String
        name =
            String.join "." expected.name
    in
    firstJust
        [ \() -> when (expected.name /= actual.name) ("The module " ++ name ++ " is " ++ String.join "." actual.name ++ ".")
        , \() -> listDifference ("What " ++ name ++ " exposes") expected.exposed actual.exposed
        , \() -> when (expected.documentation /= actual.documentation) ("The documentation of the module " ++ name ++ " differs.")
        , \() -> declarationsDifference name expected.declarations actual.declarations
        ]


declarationsDifference : String -> Dict String CanonicalDeclaration -> Dict String CanonicalDeclaration -> Maybe String
declarationsDifference moduleName expected actual =
    firstJust
        [ \() -> listDifference ("The declarations of " ++ moduleName) (Dict.keys expected) (Dict.keys actual)
        , \() ->
            Dict.toList expected
                |> List.filterMap
                    (\( name, e ) ->
                        Dict.get name actual
                            |> Maybe.andThen (declarationDifference e)
                            |> Maybe.map (\difference -> moduleName ++ "." ++ name ++ ": " ++ difference)
                    )
                |> List.head
        ]


declarationDifference : CanonicalDeclaration -> CanonicalDeclaration -> Maybe String
declarationDifference expected actual =
    firstJust
        [ \() -> when (expected.signature /= actual.signature) (showChange "the type" (showMaybe expected.signature) (showMaybe actual.signature))
        , \() -> when (expected.documentation /= actual.documentation) (showChange "the documentation" (showMaybe expected.documentation) (showMaybe actual.documentation))
        , \() ->
            Maybe.map2 firstDifference expected.body actual.body
                |> Maybe.andThen identity
                |> Maybe.map (\( e, a ) -> showChange "the code" (show e) (show a))
        ]


listDifference : String -> List String -> List String -> Maybe String
listDifference what expected actual =
    let
        missing : List String
        missing =
            List.filter (\item -> not (List.member item actual)) expected

        extra : List String
        extra =
            List.filter (\item -> not (List.member item expected)) actual
    in
    when (missing /= [] || extra /= [])
        (what ++ " differ. Missing: " ++ String.join ", " missing ++ ". Extra: " ++ String.join ", " extra ++ ".")


showChange : String -> String -> String -> String
showChange what expected actual =
    what ++ " differs.\n    expected: " ++ expected ++ "\n    actual:   " ++ actual


showMaybe : Maybe String -> String
showMaybe =
    Maybe.withDefault "(none)"


firstJust : List (() -> Maybe a) -> Maybe a
firstJust checks =
    case checks of
        [] ->
            Nothing

        check :: rest ->
            case check () of
                Nothing ->
                    firstJust rest

                found ->
                    found


when : Bool -> a -> Maybe a
when condition value =
    if condition then
        Just value

    else
        Nothing


{-| The smallest parts of two expressions that differ: the expressions
themselves, unless they have the same shape, in which case the first of their
parts that differ.
-}
firstDifference : Expr -> Expr -> Maybe ( Expr, Expr )
firstDifference expected actual =
    if expected == actual then
        Nothing

    else
        let
            ( expectedShape, expectedParts ) =
                parts expected

            ( actualShape, actualParts ) =
                parts actual
        in
        if expectedShape == actualShape && List.length expectedParts == List.length actualParts then
            List.map2 firstDifference expectedParts actualParts
                |> List.filterMap identity
                |> List.head
                |> Maybe.withDefault ( expected, actual )
                |> Just

        else
            Just ( expected, actual )


{-| An expression split into its shape, with every sub-expression replaced by
the same placeholder, and its sub-expressions, in order.
-}
parts : Expr -> ( Expr, List Expr )
parts expr =
    case expr of
        Apply head arguments ->
            ( Apply hole (holes arguments), head :: arguments )

        Operator operator left right ->
            ( Operator operator hole hole, [ left, right ] )

        If condition whenTrue whenFalse ->
            ( If hole hole hole, [ condition, whenTrue, whenFalse ] )

        Negate inner ->
            ( Negate hole, [ inner ] )

        Tuple items ->
            ( Tuple (holes items), items )

        ListOf items ->
            ( ListOf (holes items), items )

        Record fields ->
            ( Record (holeFields fields), List.map Tuple.second fields )

        Update record fields ->
            ( Update record (holeFields fields), List.map Tuple.second fields )

        Access record field ->
            ( Access hole field, [ record ] )

        Lambda arguments body ->
            ( Lambda arguments hole, [ body ] )

        Let bindings body ->
            ( Let (List.map holeBinding bindings) hole, List.map bindingValue bindings ++ [ body ] )

        Case subject branches ->
            ( Case hole (holeFields branches), subject :: List.map Tuple.second branches )

        _ ->
            ( expr, [] )


hole : Expr
hole =
    Lit LUnit


holes : List a -> List Expr
holes =
    List.map (always hole)


holeFields : List ( a, Expr ) -> List ( a, Expr )
holeFields =
    List.map (Tuple.mapSecond (always hole))


holeBinding : LetBinding -> LetBinding
holeBinding binding =
    case binding of
        LetValue index _ ->
            LetValue index hole

        LetPattern pattern _ ->
            LetPattern pattern hole


bindingValue : LetBinding -> Expr
bindingValue binding =
    case binding of
        LetValue _ value ->
            value

        LetPattern _ value ->
            value



-- TEXT


{-| An expression as text, close to Elm, for the messages. Local variables are
`v0`, `v1`… in the order they are bound.
-}
show : Expr -> String
show expr =
    case expr of
        Ref name ->
            showName name

        Apply head arguments ->
            String.join " " (List.map showAtom (head :: arguments))

        Operator operator left right ->
            showAtom left ++ " " ++ operator ++ " " ++ showAtom right

        If condition whenTrue whenFalse ->
            "if " ++ show condition ++ " then " ++ show whenTrue ++ " else " ++ show whenFalse

        Lambda arguments body ->
            "\\" ++ String.join " " (List.map showPattern arguments) ++ " -> " ++ show body

        Let bindings body ->
            "let " ++ String.join "; " (List.map showBinding bindings) ++ " in " ++ show body

        Case subject branches ->
            "case " ++ show subject ++ " of " ++ String.join "; " (List.map (\( p, e ) -> showPattern p ++ " -> " ++ show e) branches)

        _ ->
            showAtom expr


showAtom : Expr -> String
showAtom expr =
    case expr of
        Ref name ->
            showName name

        Lit lit ->
            showLiteral lit

        OperatorFunction operator ->
            "(" ++ operator ++ ")"

        Accessor field ->
            "." ++ field

        Access record field ->
            showAtom record ++ "." ++ field

        Negate inner ->
            "-" ++ showAtom inner

        Tuple items ->
            "( " ++ String.join ", " (List.map show items) ++ " )"

        ListOf items ->
            "[ " ++ String.join ", " (List.map show items) ++ " ]"

        Record fields ->
            "{ " ++ String.join ", " (List.map (\( f, e ) -> f ++ " = " ++ show e) fields) ++ " }"

        Update record fields ->
            "{ " ++ showName record ++ " | " ++ String.join ", " (List.map (\( f, e ) -> f ++ " = " ++ show e) fields) ++ " }"

        Glsl code ->
            "[glsl|" ++ String.left 20 code ++ "…|]"

        _ ->
            "(" ++ show expr ++ ")"


showBinding : LetBinding -> String
showBinding binding =
    case binding of
        LetValue index value ->
            "v" ++ String.fromInt index ++ " = " ++ show value

        LetPattern pattern value ->
            showPattern pattern ++ " = " ++ show value


showName : Name -> String
showName name =
    case name of
        Local index ->
            "v" ++ String.fromInt index

        Global ( moduleName, value ) ->
            String.join "." (moduleName ++ [ value ])

        Unresolved ( moduleName, value ) ->
            String.join "." (moduleName ++ [ value ]) ++ "(?)"


showPattern : Pattern -> String
showPattern pattern =
    case pattern of
        PAny ->
            "_"

        PVar index ->
            "v" ++ String.fromInt index

        PLit lit ->
            showLiteral lit

        PTuple items ->
            "( " ++ String.join ", " (List.map showPattern items) ++ " )"

        PRecord fields ->
            "{ " ++ String.join ", " (List.map (\( f, i ) -> f ++ "=v" ++ String.fromInt i) fields) ++ " }"

        PCons head tail ->
            "(" ++ showPattern head ++ " :: " ++ showPattern tail ++ ")"

        PList items ->
            "[ " ++ String.join ", " (List.map showPattern items) ++ " ]"

        PConstructor name arguments ->
            "(" ++ String.join " " (showName name :: List.map showPattern arguments) ++ ")"

        PAs inner index ->
            "(" ++ showPattern inner ++ " as v" ++ String.fromInt index ++ ")"


showLiteral : Literal -> String
showLiteral lit =
    case lit of
        LUnit ->
            "()"

        LInt int ->
            String.fromInt int

        LFloat float ->
            String.fromFloat float

        LString string ->
            "\"" ++ string ++ "\""

        LChar char ->
            "'" ++ String.fromChar char ++ "'"
