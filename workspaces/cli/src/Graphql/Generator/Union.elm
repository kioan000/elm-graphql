module Graphql.Generator.Union exposing (generate)

{-| The module of a union: its fragments, one for each type it can be.
-}

import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Fragments as Fragments
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)


generate : Context -> List String -> List ClassCaseName -> String
generate context moduleName possibleTypes =
    possibleTypes
        |> List.map (\name -> { name = name, scope = ( context.apiSubmodule ++ [ "Object" ], ClassCaseName.normalized name ) })
        |> Fragments.declarations
            { documentation = "Build up a selection for this Union by passing in a Fragments record."
            , scope = scopeOf moduleName
            }
        |> GeneratedImports.file moduleName [ GeneratedImports.builderObject, GeneratedImports.selectionSet ]


{-| The scope type of the union, in the module `Union`: the last part of the
name of its module.
-}
scopeOf : List String -> ( List String, String )
scopeOf moduleName =
    case List.reverse moduleName of
        name :: rest ->
            ( List.reverse rest, name )

        [] ->
            ( [], "" )
