module Graphql.Generator.Query exposing (generate)

{-| The module Query: the fields of the query type, like those of an object,
with the scope type `Graphql.Operation.RootQuery`.
-}

import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Object as Object
import Graphql.Parser.Type exposing (Field)


generate : Context -> List String -> List Field -> String
generate context moduleName fields =
    Object.generate context context.query moduleName fields
