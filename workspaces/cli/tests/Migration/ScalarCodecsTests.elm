module Migration.ScalarCodecsTests exposing (all)

{-| The generator of the module ScalarCodecs, old and new.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.ScalarCodecs as ScalarCodecs
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))
import GraphqlFuzz
import Migration
import Migration.Legacy.ScalarCodecs as Legacy
import Test exposing (Test, fuzz2)


all : Test
all =
    fuzz2 contextFuzzer
        (Fuzz.listOfLengthBetween 0 6 typeDefinitionFuzzer)
        "the new generator of ScalarCodecs writes the same program as the old one"
    <|
        \context typeDefinitions ->
            Migration.expectSameFiles
                [ Legacy.generate context typeDefinitions ]
                [ ScalarCodecs.generate context typeDefinitions ]


{-| A context with one base module or another, the only part of it that this
generator reads.
-}
contextFuzzer : Fuzzer Context
contextFuzzer =
    Fuzz.oneOfValues [ [ "Api" ], [ "My", "Api" ] ]
        |> Fuzz.map (\apiSubmodule -> { stub | apiSubmodule = apiSubmodule })


stub : Context
stub =
    Context.stub


{-| Mostly scalars, among them those that GraphQL defines, and other kinds of
types.
-}
typeDefinitionFuzzer : Fuzzer TypeDefinition
typeDefinitionFuzzer =
    Fuzz.frequency
        [ ( 3, scalarFuzzer )
        , ( 1, GraphqlFuzz.typeDefinitionFuzzer )
        ]


scalarFuzzer : Fuzzer TypeDefinition
scalarFuzzer =
    Fuzz.map2 (\name description -> TypeDefinition (ClassCaseName.build name) Type.ScalarType description)
        scalarNameFuzzer
        GraphqlFuzz.descriptionFuzzer


scalarNameFuzzer : Fuzzer String
scalarNameFuzzer =
    Fuzz.oneOf
        [ GraphqlFuzz.graphqlNameFuzzer
        , Fuzz.oneOfValues [ "Boolean", "String", "Int", "Float", "ID" ]
        ]
