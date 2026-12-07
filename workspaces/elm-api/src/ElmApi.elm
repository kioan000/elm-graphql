module ElmApi exposing (SourceFile, extract, moduleApi)

{-| The public API of a set of Elm modules, as lines of text.

Each line is one thing that the modules expose: a value and its type, a type
alias, or a custom type with the constructors it exposes. Types are in the
canonical form of `ElmApi.Print`, and the lines are sorted, so two versions of
the same modules give the same lines when they expose the same API, whatever the
formatting, the imports or the order of the code.

Documentation comments are not part of the lines.

@docs SourceFile, extract, moduleApi

-}

import Elm.Parser
import Elm.Processing
import Elm.Syntax.Declaration exposing (Declaration(..))
import Elm.Syntax.Exposing exposing (Exposing(..), TopLevelExpose(..))
import Elm.Syntax.File exposing (File)
import Elm.Syntax.Module as Module
import Elm.Syntax.ModuleName exposing (ModuleName)
import Elm.Syntax.Node as Node exposing (Node)
import Elm.Syntax.Type exposing (ValueConstructor)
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
            Ok (List.sort (List.concatMap (Result.withDefault []) results))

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
                |> List.map (declarationApi (Resolve.context file) moduleName exposing_)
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
            List.foldl
                (\item found ->
                    case Node.value item of
                        FunctionExpose exposedName ->
                            if exposedName == name then
                                Exposed

                            else
                                found

                        TypeOrAliasExpose exposedName ->
                            if exposedName == name then
                                Exposed

                            else
                                found

                        TypeExpose exposedType ->
                            if exposedType.name /= name then
                                found

                            else if exposedType.open == Nothing then
                                Exposed

                            else
                                WithConstructors

                        InfixExpose _ ->
                            found
                )
                Hidden
                items


declarationApi : Resolve.Context -> ModuleName -> Exposing -> Node Declaration -> Result String (List String)
declarationApi context moduleName exposing_ declaration =
    let
        qualified : String -> String
        qualified name =
            String.join "." (moduleName ++ [ name ])

        whenExposed : String -> (Exposed -> Result String (List String)) -> Result String (List String)
        whenExposed name toLines =
            case exposed exposing_ name of
                Hidden ->
                    Ok []

                visibility ->
                    toLines visibility
                        |> Result.mapError (\error -> qualified name ++ ": " ++ error)
    in
    case Node.value declaration of
        FunctionDeclaration function ->
            let
                name : String
                name =
                    Node.value (Node.value function.declaration).name
            in
            whenExposed name
                (\_ ->
                    case function.signature of
                        Nothing ->
                            Err "it has no type annotation, so its type is not part of the text."

                        Just signature ->
                            Print.canonical context (Node.value signature).typeAnnotation
                                |> Result.map
                                    (\type_ ->
                                        [ qualified name ++ " : " ++ printTypes [] [ type_ ] ]
                                    )
                )

        AliasDeclaration alias ->
            let
                name : String
                name =
                    Node.value alias.name
            in
            whenExposed name
                (\_ ->
                    Print.canonical context alias.typeAnnotation
                        |> Result.map
                            (\type_ ->
                                let
                                    ( generics, types ) =
                                        Print.variableNames (List.map Node.value alias.generics) [ type_ ]
                                in
                                [ "type alias " ++ String.join " " (qualified name :: generics) ++ " = " ++ String.join "" (List.map Print.print types) ]
                            )
                )

        CustomTypeDeclaration custom ->
            let
                name : String
                name =
                    Node.value custom.name
            in
            whenExposed name
                (\visibility ->
                    let
                        constructors : Result String (List ( String, List CanonicalType ))
                        constructors =
                            if visibility == WithConstructors then
                                custom.constructors
                                    |> List.map (Node.value >> canonicalConstructor context)
                                    |> List.foldr (Result.map2 (::)) (Ok [])

                            else
                                Ok []
                    in
                    Result.map
                        (\list ->
                            let
                                ( generics, _ ) =
                                    Print.variableNames (List.map Node.value custom.generics) (List.concatMap Tuple.second list)

                                head : String
                                head =
                                    "type " ++ String.join " " (qualified name :: generics)
                            in
                            case list of
                                [] ->
                                    [ head ]

                                _ ->
                                    [ head ++ " = " ++ String.join " | " (List.map (printConstructor (List.map Node.value custom.generics)) list) ]
                        )
                        constructors
                )

        PortDeclaration signature ->
            let
                name : String
                name =
                    Node.value signature.name
            in
            whenExposed name
                (\_ ->
                    Print.canonical context signature.typeAnnotation
                        |> Result.map (\type_ -> [ "port " ++ qualified name ++ " : " ++ printTypes [] [ type_ ] ])
                )

        InfixDeclaration _ ->
            Ok []

        Destructuring _ _ ->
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
