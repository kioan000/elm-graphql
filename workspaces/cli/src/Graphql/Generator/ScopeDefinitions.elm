module Graphql.Generator.ScopeDefinitions exposing (generate)

{-| The modules of scopes: `Union`, `Object` and `Interface` under the base
module. Each one has a type for each GraphQL type of its kind. The generated
code uses those types as phantom types, to tell which selection sets go
together. A module with no type has a placeholder, so that it still compiles.
-}

import Elm
import Elm.Annotation as Type
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


generate : List String -> List TypeDefinition -> List ( List String, String )
generate apiSubmodule typeDefs =
    [ scope "Union" isUnion apiSubmodule typeDefs
    , scope "Object" isObject apiSubmodule typeDefs
    , scope "Interface" isInterface apiSubmodule typeDefs
    ]


scope : String -> (Type.DefinableType -> Bool) -> List String -> List TypeDefinition -> ( List String, String )
scope scopeName isOfKind apiSubmodule typeDefinitions =
    let
        moduleName : List String
        moduleName =
            apiSubmodule ++ [ scopeName ]
    in
    ( moduleName
    , typeDefinitions
        |> List.filterMap (\(TypeDefinition name definableType _) -> when (isOfKind definableType) name)
        |> declarations
        |> GeneratedImports.file moduleName []
    )


when : Bool -> a -> Maybe a
when condition value =
    if condition then
        Just value

    else
        Nothing


declarations : List ClassCaseName -> List Elm.Declaration
declarations names =
    case names of
        [] ->
            [ placeholder ]

        _ ->
            List.map phantomType names


phantomType : ClassCaseName -> Elm.Declaration
phantomType name =
    Elm.customType (ClassCaseName.normalized name) [ Elm.variant (ClassCaseName.normalized name) ]
        |> Elm.exposeConstructor


placeholder : Elm.Declaration
placeholder =
    Elm.string ""
        |> Elm.withType Type.string
        |> Elm.declaration "placeholder"
        |> Elm.expose


isObject : Type.DefinableType -> Bool
isObject definableType =
    case definableType of
        Type.ObjectType _ _ ->
            True

        _ ->
            False


isUnion : Type.DefinableType -> Bool
isUnion definableType =
    case definableType of
        Type.UnionType _ ->
            True

        _ ->
            False


isInterface : Type.DefinableType -> Bool
isInterface definableType =
    case definableType of
        Type.InterfaceType _ _ ->
            True

        _ ->
            False
