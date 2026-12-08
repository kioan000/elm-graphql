module Graphql.Generator.Object exposing (generate)

{-| The module of an object: the declarations of each of its fields.
-}

import Elm
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Field as Field
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type


generate : Context -> ClassCaseName -> List String -> List Type.Field -> String
generate context name moduleName fields =
    fields
        |> List.concatMap (Field.forObject context (GeneratedModule.scopeType (GeneratedModule.object context name)))
        |> (::) (Elm.docs (introduction context name))
        |> GeneratedImports.file moduleName imports


{-| The first line of the documentation of the module. The query, mutation and
subscription types are objects too.
-}
introduction : Context -> ClassCaseName -> String
introduction context name =
    if name == context.query then
        "The fields of the query type."

    else if Just name == context.mutation then
        "The fields of the mutation type."

    else if Just name == context.subscription then
        "The fields of the subscription type."

    else
        "The fields of the object `" ++ ClassCaseName.normalized name ++ "`."


imports : List GeneratedImports.Import
imports =
    [ GeneratedImports.builderArgument
    , GeneratedImports.builderObject
    , GeneratedImports.selectionSet
    , GeneratedImports.optionalArgument
    , GeneratedImports.operation
    , GeneratedImports.jsonDecode
    , GeneratedImports.internalEncode
    ]
