module Migration.EnumTests exposing (all)

{-| The Enum generator, old and new. Until the elm-codegen Enum exists, `new`
is the old generator itself: the test already runs its fuzzers and the
comparison, and the new generator only has to take its place.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Enum as Enum
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type exposing (EnumValue)
import GraphqlFuzz
import Migration
import Test exposing (Test, fuzz)


all : Test
all =
    fuzz enumInputFuzzer "the new Enum generator writes the same program as the old one" <|
        \input -> Migration.expectSameProgram (old input) (new input)


type alias EnumInput =
    { name : ClassCaseName
    , values : List EnumValue
    , description : Maybe String
    }


old : EnumInput -> String
old input =
    Enum.generate input.name (moduleName input) input.values input.description


new : EnumInput -> String
new =
    old


{-| The module of an enum, as the generator names it under the base `Api`.
-}
moduleName : EnumInput -> List String
moduleName input =
    [ "Api", "Enum", ClassCaseName.normalized input.name ]


{-| An enum: a name, one to five values, and a description.
-}
enumInputFuzzer : Fuzzer EnumInput
enumInputFuzzer =
    Fuzz.map3 EnumInput
        (Fuzz.map ClassCaseName.build GraphqlFuzz.graphqlNameFuzzer)
        (Fuzz.listOfLengthBetween 1 5 GraphqlFuzz.enumValueFuzzer)
        GraphqlFuzz.descriptionFuzzer
