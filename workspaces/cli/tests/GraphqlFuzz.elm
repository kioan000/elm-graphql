module GraphqlFuzz exposing (descriptionFuzzer, enumValueFuzzer, graphqlNameFuzzer)

{-| Fuzzers of the pieces of a GraphQL schema, for the tests of the generator.
Each one is small on purpose: few letters, short lists. A fuzzer finds more
when the same characters and names come back often.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type exposing (EnumValue)


{-| A GraphQL name: a first character, then up to six more.
-}
graphqlNameFuzzer : Fuzzer String
graphqlNameFuzzer =
    Fuzz.map2 (\first rest -> String.fromList (first :: rest))
        firstNameCharFuzzer
        (nameCharFuzzer |> Fuzz.listOfLengthBetween 0 6)


{-| The first character of a GraphQL name: a letter or `_`. The letters are few
and in both cases, so that the fuzzer meets underscores and changes of case
often.
-}
firstNameCharFuzzer : Fuzzer Char
firstNameCharFuzzer =
    Fuzz.oneOfValues [ '_', 'a', 'b', 'X', 'Y' ]


{-| A character after the first one of a GraphQL name: the same letters and `_`,
and digits.
-}
nameCharFuzzer : Fuzzer Char
nameCharFuzzer =
    Fuzz.oneOfValues [ '_', 'a', 'b', 'X', 'Y', '0', '1' ]


{-| The description of a type, a field or a value, which may be missing: up to
twenty characters of `descriptionCharFuzzer`.
-}
descriptionFuzzer : Fuzzer (Maybe String)
descriptionFuzzer =
    descriptionCharFuzzer
        |> Fuzz.listOfLengthBetween 0 20
        |> Fuzz.map String.fromList
        |> Fuzz.maybe


{-| A character of a description: letters, spaces, line breaks and the
punctuation of Markdown. Not `{`, `-` and `}`: a description that contains
`{-` or `-}` breaks the comment that holds it, in the code of today.
-}
descriptionCharFuzzer : Fuzzer Char
descriptionCharFuzzer =
    Fuzz.oneOfValues [ 'a', 'B', ' ', '\n', '.', ',', '_', '*', '`', '"', '\\', '<', '>', '[', ']' ]


{-| A value of an enum: a name and a description.
-}
enumValueFuzzer : Fuzzer EnumValue
enumValueFuzzer =
    Fuzz.map2 (\name valueDescription -> { name = ClassCaseName.build name, description = valueDescription })
        graphqlNameFuzzer
        descriptionFuzzer
