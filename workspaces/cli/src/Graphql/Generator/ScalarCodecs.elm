module Graphql.Generator.ScalarCodecs exposing (generate)

{-| The module ScalarCodecs under the base module: the codecs of the custom
scalars that the generated code uses when there is no `--scalar-codecs`. Each
scalar gets a type alias and its default codec. It is also the template of a
module of codecs written by hand. With no custom scalar, it has a placeholder.
-}

import Elm
import Elm.Annotation as Type
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


generate : Context -> List TypeDefinition -> ( List String, String )
generate context typeDefs =
    let
        moduleName : List String
        moduleName =
            context.apiSubmodule ++ [ "ScalarCodecs" ]
    in
    ( moduleName
    , typeDefs
        |> List.filterMap customScalar
        |> List.map ClassCaseName.normalized
        |> declarations (context.apiSubmodule ++ [ "Scalar" ])
        |> GeneratedImports.file moduleName [ GeneratedImports.jsonDecode, GeneratedImports.scalar context.apiSubmodule ]
    )


declarations : List String -> List String -> List Elm.Declaration
declarations scalarModule scalars =
    case scalars of
        [] ->
            [ placeholder ]

        _ ->
            List.map (typeAlias scalarModule) scalars ++ [ codecs scalarModule scalars ]


{-| A scalar, as the module Scalar defines it.
-}
typeAlias : List String -> String -> Elm.Declaration
typeAlias scalarModule scalar =
    Type.named scalarModule scalar
        |> Elm.alias scalar
        |> Elm.expose


{-| `codecs`: the default codec of each scalar.
-}
codecs : List String -> List String -> Elm.Declaration
codecs scalarModule scalars =
    let
        defaultCodecs : Elm.Expression
        defaultCodecs =
            Elm.value { importFrom = scalarModule, name = "defaultCodecs", annotation = Nothing }
    in
    scalars
        |> List.map (\scalar -> ( "codec" ++ scalar, Elm.get ("codec" ++ scalar) defaultCodecs ))
        |> Elm.record
        |> List.singleton
        |> Elm.apply (Elm.value { importFrom = scalarModule, name = "defineCodecs", annotation = Nothing })
        |> Elm.withType (Type.namedWith scalarModule "Codecs" (List.map (Type.named []) scalars))
        |> Elm.declaration "codecs"
        |> Elm.expose


placeholder : Elm.Declaration
placeholder =
    Elm.string ""
        |> Elm.withType Type.string
        |> Elm.declaration "placeholder"
        |> Elm.expose


{-| The name of a scalar of the schema that is not one of the scalars that
GraphQL defines. `ID` is not left out: it has a codec.
-}
customScalar : TypeDefinition -> Maybe ClassCaseName
customScalar (TypeDefinition name definableType _) =
    case definableType of
        Type.ScalarType ->
            if List.member (ClassCaseName.raw name) builtInNames then
                Nothing

            else
                Just name

        _ ->
            Nothing


builtInNames : List String
builtInNames =
    [ "Boolean"
    , "String"
    , "Int"
    , "Float"
    ]
