module Graphql.Generator.Union exposing (generate)

{-| The module of a union: its fragments, one for each type it can be.
-}

import Elm
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Fragments as Fragments
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Parser.ClassCaseName exposing (ClassCaseName)


generate : Context -> List String -> List ClassCaseName -> String
generate context moduleName possibleTypes =
    (possibleTypes
        |> List.map (\name -> { name = name, scope = GeneratedModule.scopeType (GeneratedModule.object context name) })
        |> Fragments.declarations
            { documentation = "Build up a selection for this Union by passing in a Fragments record."
            , scope = GeneratedModule.scopeType moduleName
            }
        |> (::) (Elm.docs ("The fragments of the union `" ++ typeName moduleName ++ "`."))
    )
        |> GeneratedImports.file moduleName [ GeneratedImports.builderObject, GeneratedImports.selectionSet, GeneratedImports.operation ]


{-| The name of the type of a module, the last part of its name.
-}
typeName : List String -> String
typeName moduleName =
    moduleName |> List.reverse |> List.head |> Maybe.withDefault ""
