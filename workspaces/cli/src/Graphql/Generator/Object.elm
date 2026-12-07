module Graphql.Generator.Object exposing (generate)

{-| The module of an object: the declarations of each of its fields.
-}

import Elm
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Field as Field
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Parser.ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type


generate : Context -> ClassCaseName -> List String -> List Type.Field -> String
generate context name moduleName fields =
    fields
        |> List.concatMap (Field.forObject context (GeneratedModule.scopeType (GeneratedModule.object context name)))
        |> Elm.fileWith moduleName { docs = "", aliases = aliases }
        |> .contents


aliases : List ( List String, String )
aliases =
    [ ( [ "Graphql", "Internal", "Builder", "Argument" ], "Argument" )
    , ( [ "Graphql", "Internal", "Builder", "Object" ], "Object" )
    , ( [ "Graphql", "Internal", "Encode" ], "Encode" )
    , ( [ "Json", "Decode" ], "Decode" )
    ]
