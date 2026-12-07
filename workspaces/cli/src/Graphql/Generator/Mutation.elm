module Graphql.Generator.Mutation exposing (generate)

{-| The module Mutation: the fields of the mutation type, like those of an object,
with the scope type `Graphql.Operation.RootMutation`.
-}

import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Object as Object
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type exposing (Field)


generate : Context -> List String -> List Field -> String
generate context moduleName fields =
    Object.generate context (context.mutation |> Maybe.withDefault (ClassCaseName.build "")) moduleName fields
