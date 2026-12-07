module Graphql.Generator.Object exposing (generate)

{-| The module of an object: the declarations of each of its fields.
-}

import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Field as Field
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Parser.ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type


generate : Context -> ClassCaseName -> List String -> List Type.Field -> String
generate context name moduleName fields =
    fields
        |> List.concatMap (Field.forObject context (GeneratedModule.scopeType (GeneratedModule.object context name)))
        |> GeneratedImports.file moduleName imports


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
