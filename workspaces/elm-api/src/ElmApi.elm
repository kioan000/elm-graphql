module ElmApi exposing (SourceFile, extract, moduleApi, declarationText)

{-| The public API of a set of Elm modules, as lines of text.

Each line is one thing that the modules expose: a value and its type, a type
alias, or a custom type with the constructors it exposes. Types are in the
canonical form of `ElmApi.Print`, and the lines are sorted, so two versions of
the same modules give the same lines when they expose the same API, whatever the
formatting, the imports or the order of the code.

Documentation comments are not part of the lines.

@docs SourceFile, extract, moduleApi, declarationText

-}

import Elm.Parser
import Elm.Processing
import Elm.Syntax.Declaration exposing (Declaration(..))
import Elm.Syntax.Exposing exposing (Exposing(..), TopLevelExpose(..))
import Elm.Syntax.File exposing (File)
import Elm.Syntax.Module as Module
import Elm.Syntax.ModuleName exposing (ModuleName)
import Elm.Syntax.Node as Node exposing (Node(..))
import Elm.Syntax.Signature exposing (Signature)
import Elm.Syntax.Type exposing (Type, ValueConstructor)
import Elm.Syntax.TypeAlias exposing (TypeAlias)
import ElmApi.Print as Print exposing (CanonicalType)
import ElmApi.Resolve as Resolve


{-| An Elm file: its path, for the errors, and its text.
-}
type alias SourceFile =
    { path : String
    , source : String
    }


{-| The sorted API lines of all the files, or one error for each file that
could not be read.
-}
extract : List SourceFile -> Result (List String) (List String)
extract files =
    let
        results : List (Result String (List String))
        results =
            List.map
                (\file ->
                    moduleApi file.source
                        |> Result.mapError (\error -> file.path ++ ": " ++ error)
                )
                files
    in
    case List.filterMap errorOf results of
        [] ->
            results
                |> List.concatMap (Result.withDefault [])
                |> List.sort
                |> Ok

        errors ->
            Err errors


errorOf : Result e a -> Maybe e
errorOf result =
    case result of
        Err error ->
            Just error

        Ok _ ->
            Nothing


{-| The API lines of one module, in the order of its declarations.
-}
moduleApi : String -> Result String (List String)
moduleApi source =
    case Elm.Parser.parse source of
        Err _ ->
            Err "The file is not valid Elm."

        Ok raw ->
            let
                file : File
                file =
                    Elm.Processing.process Elm.Processing.init raw

                moduleName : ModuleName
                moduleName =
                    Module.moduleName (Node.value file.moduleDefinition)

                exposing_ : Exposing
                exposing_ =
                    Module.exposingList (Node.value file.moduleDefinition)
            in
            file.declarations
                |> List.map (declarationApi (Resolve.context [] file) moduleName exposing_)
                |> List.foldr (Result.map2 (++)) (Ok [])


{-| What a module exposes of one declaration.
-}
type Exposed
    = Hidden
    | Exposed
    | WithConstructors


exposed : Exposing -> String -> Exposed
exposed exposing_ name =
    case exposing_ of
        All _ ->
            WithConstructors

        Explicit items ->
            -- When a name is exposed twice, the last one counts.
            items
                |> List.filterMap (Node.value >> exposedAs name)
                |> List.reverse
                |> List.head
                |> Maybe.withDefault Hidden


{-| How one item of an `exposing` list exposes a name, if it is about that name.
-}
exposedAs : String -> TopLevelExpose -> Maybe Exposed
exposedAs name item =
    case item of
        FunctionExpose exposedName ->
            when (exposedName == name) Exposed

        TypeOrAliasExpose exposedName ->
            when (exposedName == name) Exposed

        TypeExpose exposedType ->
            when (exposedType.name == name) (typeExposure exposedType.open)

        InfixExpose _ ->
            Nothing


{-| `Type(..)` exposes the constructors, `Type` alone does not.
-}
typeExposure : Maybe open -> Exposed
typeExposure open =
    case open of
        Just _ ->
            WithConstructors

        Nothing ->
            Exposed


when : Bool -> a -> Maybe a
when condition value =
    if condition then
        Just value

    else
        Nothing


{-| What a module exposes of a declaration: the API lines of it, if any.
-}
declarationApi : Resolve.Context -> ModuleName -> Exposing -> Node Declaration -> Result String (List String)
declarationApi context moduleName exposing_ declaration =
    case declarationName (Node.value declaration) of
        Nothing ->
            Ok []

        Just name ->
            let
                qualified : String
                qualified =
                    String.join "." (moduleName ++ [ name ])
            in
            case exposed exposing_ name of
                Hidden ->
                    Ok []

                visibility ->
                    declarationLines context qualified visibility (Node.value declaration)
                        |> Result.mapError (\error -> qualified ++ ": " ++ error)


{-| The text of a declaration, as if its module exposed all of it, constructors
included. For a value without a type annotation, an error.
-}
declarationText : Resolve.Context -> ModuleName -> Declaration -> Result String (List String)
declarationText context moduleName declaration =
    case declarationName declaration of
        Nothing ->
            Ok []

        Just name ->
            declarationLines context (String.join "." (moduleName ++ [ name ])) WithConstructors declaration


declarationName : Declaration -> Maybe String
declarationName declaration =
    case declaration of
        FunctionDeclaration function ->
            function.declaration |> Node.value |> .name |> Node.value |> Just

        AliasDeclaration alias ->
            Just (Node.value alias.name)

        CustomTypeDeclaration custom ->
            Just (Node.value custom.name)

        PortDeclaration signature ->
            Just (Node.value signature.name)

        InfixDeclaration _ ->
            Nothing

        Destructuring _ _ ->
            Nothing


{-| The API lines of an exposed declaration, with its qualified name.
-}
declarationLines : Resolve.Context -> String -> Exposed -> Declaration -> Result String (List String)
declarationLines context qualified visibility declaration =
    case declaration of
        FunctionDeclaration function ->
            valueLines context qualified function.signature

        AliasDeclaration alias ->
            aliasLines context qualified alias

        CustomTypeDeclaration custom ->
            customTypeLines context qualified visibility custom

        PortDeclaration signature ->
            Print.canonical context signature.typeAnnotation
                |> Result.map (\type_ -> [ "port " ++ qualified ++ " : " ++ printTypes [] [ type_ ] ])

        InfixDeclaration _ ->
            Ok []

        Destructuring _ _ ->
            Ok []


valueLines : Resolve.Context -> String -> Maybe (Node Signature) -> Result String (List String)
valueLines context qualified signature =
    case signature of
        Nothing ->
            Err "it has no type annotation, so its type is not part of the text."

        Just (Node _ { typeAnnotation }) ->
            Print.canonical context typeAnnotation
                |> Result.map (\type_ -> [ qualified ++ " : " ++ printTypes [] [ type_ ] ])


aliasLines : Resolve.Context -> String -> TypeAlias -> Result String (List String)
aliasLines context qualified alias =
    Print.canonical context alias.typeAnnotation
        |> Result.map
            (\type_ ->
                let
                    ( generics, types ) =
                        Print.variableNames (List.map Node.value alias.generics) [ type_ ]
                in
                [ "type alias " ++ String.join " " (qualified :: generics) ++ " = " ++ String.join "" (List.map Print.print types) ]
            )


{-| A custom type, with its constructors when the module exposes them.
-}
customTypeLines : Resolve.Context -> String -> Exposed -> Type -> Result String (List String)
customTypeLines context qualified visibility custom =
    let
        declared : List String
        declared =
            List.map Node.value custom.generics
    in
    exposedConstructors context visibility custom
        |> Result.map
            (\constructors ->
                let
                    ( generics, _ ) =
                        Print.variableNames declared (List.concatMap Tuple.second constructors)

                    head : String
                    head =
                        "type " ++ String.join " " (qualified :: generics)
                in
                if List.isEmpty constructors then
                    [ head ]

                else
                    [ head ++ " = " ++ String.join " | " (List.map (printConstructor declared) constructors) ]
            )


exposedConstructors : Resolve.Context -> Exposed -> Type -> Result String (List ( String, List CanonicalType ))
exposedConstructors context visibility custom =
    if visibility == WithConstructors then
        custom.constructors
            |> List.map (Node.value >> canonicalConstructor context)
            |> List.foldr (Result.map2 (::)) (Ok [])

    else
        Ok []


canonicalConstructor : Resolve.Context -> ValueConstructor -> Result String ( String, List CanonicalType )
canonicalConstructor context constructor =
    constructor.arguments
        |> List.map (Print.canonical context)
        |> List.foldr (Result.map2 (::)) (Ok [])
        |> Result.map (Tuple.pair (Node.value constructor.name))


{-| A constructor, with the variables of its type renamed like the head of the
type.
-}
printConstructor : List String -> ( String, List CanonicalType ) -> String
printConstructor generics ( name, arguments ) =
    let
        ( _, renamed ) =
            Print.variableNames generics arguments
    in
    String.join " " (name :: List.map (\argument -> printAtom argument) renamed)


printAtom : CanonicalType -> String
printAtom type_ =
    let
        text : String
        text =
            Print.print type_
    in
    case type_ of
        Print.Named _ (_ :: _) ->
            "(" ++ text ++ ")"

        Print.Function _ _ ->
            "(" ++ text ++ ")"

        _ ->
            text


printTypes : List String -> List CanonicalType -> String
printTypes declared types =
    Print.variableNames declared types
        |> Tuple.second
        |> List.map Print.print
        |> String.join ""
