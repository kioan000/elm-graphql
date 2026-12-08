module Migration.RootOperationsTests exposing (all)

{-| The generators of the modules Query, Mutation and Subscription, old and new.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Mutation as Mutation
import Graphql.Generator.Query as Query
import Graphql.Generator.Subscription as Subscription
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type
import GraphqlFuzz
import Migration
import Migration.Legacy.Mutation as LegacyMutation
import Migration.Legacy.Query as LegacyQuery
import Migration.Legacy.Subscription as LegacySubscription
import ModuleName
import Test exposing (Test, describe, fuzz2)


all : Test
all =
    describe "the new generators of the root operations write the same programs as the old ones"
        [ operation "Query" LegacyQuery.generate Query.generate
        , operation "Mutation" LegacyMutation.generate Mutation.generate
        , operation "Subscription" LegacySubscription.generate Subscription.generate
        ]


type alias Generator =
    Context -> List String -> List Type.Field -> String


operation : String -> Generator -> Generator -> Test
operation name old new =
    fuzz2 contextFuzzer GraphqlFuzz.fieldsFuzzer name <|
        \context fields ->
            let
                moduleName : List String
                moduleName =
                    context.apiSubmodule ++ [ name ]
            in
            Migration.expectSameFiles
                [ ( moduleName, old context moduleName fields ) ]
                [ ( moduleName, new context moduleName fields ) ]


{-| A context with one base module or another, with or without a module of
codecs, and with a mutation and a subscription type. Its query type is
`RootQueryObject`, which a field can have.
-}
contextFuzzer : Fuzzer Context
contextFuzzer =
    Fuzz.map2
        (\apiSubmodule codecs ->
            { stub
                | apiSubmodule = apiSubmodule
                , scalarCodecsModule = Maybe.map ModuleName.fromList codecs
                , mutation = Just (ClassCaseName.build "RootMutationObject")
                , subscription = Just (ClassCaseName.build "RootSubscriptionObject")
            }
        )
        (Fuzz.oneOfValues [ [ "Api" ], [ "My", "Api" ] ])
        (Fuzz.oneOfValues [ Nothing, Just [ "CustomScalarCodecs" ] ])


stub : Context
stub =
    Context.stub
