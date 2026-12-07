module Migration.EnumTests exposing (all)

{-| The Enum generator, old and new: the generator of today, written with
elm-codegen, against the one it replaced.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Enum as Enum
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type exposing (EnumValue)
import GraphqlFuzz
import Migration
import Migration.Legacy.Enum as Legacy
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
    Legacy.generate input.name (moduleName input) input.values input.description


new : EnumInput -> String
new input =
    Enum.generate input.name (moduleName input) input.values input.description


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
