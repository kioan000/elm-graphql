module Migration.Legacy.Query exposing (generate)

{-| The generator of the module Query before elm-codegen, word for word.
-}

import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.FieldText as FieldGenerator
import Graphql.Generator.Imports as Imports
import Graphql.Parser.Type exposing (Field)
import Migration.Legacy.StaticImports as StaticImports
import String.Interpolate exposing (interpolate)


generate : Context -> List String -> List Field -> String
generate context moduleName fields =
    prepend context moduleName fields
        ++ (List.map (FieldGenerator.generateForObject context context.query) fields |> String.join "\n\n")


prepend : Context -> List String -> List Field -> String
prepend ({ apiSubmodule } as context) moduleName fields =
    interpolate
        """module {0} exposing (..)

{2}
{1}
"""
        [ moduleName |> String.join "."
        , Imports.importsString apiSubmodule moduleName fields
        , StaticImports.all context
        ]
