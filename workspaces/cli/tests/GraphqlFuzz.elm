module GraphqlFuzz exposing (graphqlNameFuzzer)

{-| Fuzzers of the pieces of a GraphQL schema, for the tests of the generator.
Each one is small on purpose: few letters, short lists. A fuzzer finds more
when the same characters and names come back often.
-}

import Fuzz exposing (Fuzzer)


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
