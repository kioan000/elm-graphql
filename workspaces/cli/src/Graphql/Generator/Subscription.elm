module Graphql.Generator.Subscription exposing (generate)

{-| The module Subscription: the fields of the subscription type, like those of an object,
with the scope type `Graphql.Operation.RootSubscription`.
-}

import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Object as Object
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type exposing (Field)


generate : Context -> List String -> List Field -> String
generate context moduleName fields =
    Object.generate context (context.subscription |> Maybe.withDefault (ClassCaseName.build "")) moduleName fields
