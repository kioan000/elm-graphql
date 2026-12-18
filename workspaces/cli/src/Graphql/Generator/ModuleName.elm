module Graphql.Generator.ModuleName exposing (enum, enumTypeName, generate, inputObject, interface, object, scopeType, union)

import Graphql.Generator.Context exposing (Context)
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


generate : Context -> TypeDefinition -> List String
generate context (TypeDefinition name definableType _) =
    case definableType of
        Type.ObjectType _ _ ->
            if name == context.query then
                query context

            else if Just name == context.mutation then
                mutation context

            else if Just name == context.subscription then
                subscription context

            else
                object context name

        Type.ScalarType ->
            []

        Type.EnumType _ ->
            enum context name

        Type.InterfaceType _ _ ->
            interface context name

        Type.UnionType _ ->
            union context name

        Type.InputObjectType _ ->
            inputObject context

        Type.OneOfInputObjectType _ ->
            inputObject context


object : Context -> ClassCaseName -> List String
object context name =
    if name == context.query then
        [ "RootQuery" ]

    else if Just name == context.mutation then
        [ "RootMutation" ]

    else if Just name == context.subscription then
        [ "RootSubscription" ]

    else
        context.apiSubmodule ++ [ "Object", ClassCaseName.normalized name ]


{-| A scope type, such as `Api.Object.Human`, as its module and its name. The
scope types of the root operations, `RootQuery`, `RootMutation` and
`RootSubscription`, are in `Graphql.Operation`.
-}
scopeType : List String -> ( List String, String )
scopeType path =
    case List.reverse path of
        [ root ] ->
            ( [ "Graphql", "Operation" ], root )

        name :: rest ->
            ( List.reverse rest, name )

        [] ->
            ( [], "" )


inputObject : { context | apiSubmodule : List String } -> List String
inputObject { apiSubmodule } =
    apiSubmodule ++ [ "InputObject" ]


interface : Context -> ClassCaseName -> List String
interface { apiSubmodule } name =
    apiSubmodule ++ [ "Interface", ClassCaseName.normalized name ]


union : Context -> ClassCaseName -> List String
union { apiSubmodule } name =
    apiSubmodule ++ [ "Union", ClassCaseName.normalized name ]


enum : { context | apiSubmodule : List String } -> ClassCaseName -> List String
enum { apiSubmodule } name =
    apiSubmodule ++ [ "Enum", ClassCaseName.normalized name ]


enumTypeName : { context | apiSubmodule : List String } -> ClassCaseName -> List String
enumTypeName { apiSubmodule } name =
    apiSubmodule ++ [ "Enum", ClassCaseName.normalized name, ClassCaseName.normalized name ]


query : { context | apiSubmodule : List String } -> List String
query { apiSubmodule } =
    apiSubmodule ++ [ "Query" ]


mutation : { context | apiSubmodule : List String } -> List String
mutation { apiSubmodule } =
    apiSubmodule ++ [ "Mutation" ]


subscription : { context | apiSubmodule : List String } -> List String
subscription { apiSubmodule } =
    apiSubmodule ++ [ "Subscription" ]
