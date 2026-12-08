module Migration.ObjectTests exposing (all)

{-| The generator of the modules of objects, with their fields, old and new.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Object as Object
import Graphql.Parser.ClassCaseName as ClassCaseName
import GraphqlFuzz
import Migration
import Migration.Legacy.Object as Legacy
import ModuleName
import Test exposing (Test, fuzz3)


all : Test
all =
    fuzz3 contextFuzzer
        (Fuzz.map ClassCaseName.build GraphqlFuzz.graphqlNameFuzzer)
        GraphqlFuzz.fieldsFuzzer
        "the new generator of objects writes the same program as the old one"
    <|
        \context name fields ->
            let
                moduleName : List String
                moduleName =
                    context.apiSubmodule ++ [ "Object", ClassCaseName.normalized name ]
            in
            Migration.expectSameFiles
                [ ( moduleName, Legacy.generate context name moduleName fields ) ]
                [ ( moduleName, Object.generate context name moduleName fields ) ]


{-| A context with one base module or another, with or without a module of
codecs. Its query type is `RootQueryObject`, which a field can have (see
`GraphqlFuzz.fieldsFuzzer`).
-}
contextFuzzer : Fuzzer Context
contextFuzzer =
    Fuzz.map2
        (\apiSubmodule codecs ->
            { stub | apiSubmodule = apiSubmodule, scalarCodecsModule = Maybe.map ModuleName.fromList codecs }
        )
        (Fuzz.oneOfValues [ [ "Api" ], [ "My", "Api" ] ])
        (Fuzz.oneOfValues [ Nothing, Just [ "CustomScalarCodecs" ] ])


stub : Context
stub =
    Context.stub
