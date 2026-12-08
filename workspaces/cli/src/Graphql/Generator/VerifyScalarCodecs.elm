module Graphql.Generator.VerifyScalarCodecs exposing (generate)

{-| The module VerifyScalarCodecs under the base module. With `--scalar-codecs`,
it states that the codecs of that module have the type that the generated code
expects, one for each custom scalar. The command compiles it, so a wrong module
of codecs fails there, with a message about it. Without custom scalars or
without `--scalar-codecs`, it has a placeholder.
-}

import Elm
import Elm.Annotation as Type
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))
import ModuleName


generate : Context -> List TypeDefinition -> ( List String, String )
generate context typeDefs =
    let
        moduleName : List String
        moduleName =
            context.apiSubmodule ++ [ "VerifyScalarCodecs" ]
    in
    ( moduleName
    , declarations context (List.filterMap customScalar typeDefs)
        |> GeneratedImports.file moduleName []
    )


declarations : Context -> List ClassCaseName -> List Elm.Declaration
declarations context scalars =
    case ( scalars, context.scalarCodecsModule ) of
        ( _ :: _, Just scalarCodecsModule ) ->
            [ Elm.comment "This file is intended to be used to ensure that custom scalar decoder\n  files are valid. It is compiled using `elm make` by the CLI."
            , verify context.apiSubmodule (ModuleName.toList scalarCodecsModule) scalars
            ]

        _ ->
            [ placeholder ]


{-| `verify`: the codecs of the module of codecs, with the type of the codecs of
the generated code, applied to the type of each scalar in the module of codecs.
-}
verify : List String -> List String -> List ClassCaseName -> Elm.Declaration
verify apiSubmodule scalarCodecsModule scalars =
    Elm.value { importFrom = scalarCodecsModule, name = "codecs", annotation = Nothing }
        |> Elm.withType
            (scalars
                |> List.map (ClassCaseName.normalized >> Type.named scalarCodecsModule)
                |> Type.namedWith (apiSubmodule ++ [ "Scalar" ]) "Codecs"
            )
        |> Elm.declaration "verify"
        |> Elm.expose


placeholder : Elm.Declaration
placeholder =
    Elm.string ""
        |> Elm.withType Type.string
        |> Elm.declaration "placeholder"
        |> Elm.expose


{-| The name of a scalar of the schema that is not one of the scalars that
GraphQL defines.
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
