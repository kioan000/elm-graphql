module Generator.NormalizePropertiesTests exposing (all)

{-| Properties of the normalization of GraphQL names into Elm names, checked on
random GraphQL names. They hold for every generator, so they stay when the code
generation changes.
-}

import Expect
import Fuzz exposing (Fuzzer)
import Graphql.Generator.Normalize as Normalize
import Regex exposing (Regex)
import Test exposing (Test, describe, fuzz, test)


all : Test
all =
    describe "normalization of names"
        [ fuzz graphqlName "a type name becomes a valid Elm type name" <|
            \name ->
                Normalize.capitalized name
                    |> expectMatch upperName name
        , fuzz graphqlName "a field name becomes a valid Elm value name" <|
            \name ->
                Normalize.decapitalized name
                    |> expectMatch lowerName name
        , fuzz graphqlName "a field name never becomes a reserved word" <|
            \name ->
                if List.member (Normalize.decapitalized name) elmReservedWords then
                    Expect.fail (name ++ " becomes the reserved word " ++ Normalize.decapitalized name)

                else
                    Expect.pass
        , describe "names that become the same Elm name"
            -- The normalization looks at one name at a time, so it cannot keep
            -- two names apart without changing names that work today. These tests
            -- pin the known cases. Only the generator, which sees every name of a
            -- scope, can tell them apart: when it does, a property will check
            -- that two names of the same scope never become the same Elm name.
            -- (A Test.todo would say so too, but elm-test fails a run with one.)
            [ test "a name in capitals loses its underscores: B and B_" <|
                \() ->
                    ( Normalize.capitalized "B", Normalize.capitalized "B_" )
                        |> Expect.equal ( "B", "B" )
            , test "leading underscores move to the end: _a and a_" <|
                \() ->
                    ( Normalize.decapitalized "_a", Normalize.decapitalized "a_" )
                        |> Expect.equal ( "a_", "a_" )
            ]
        ]


{-| A GraphQL name: a first character, then up to six more.
-}
graphqlName : Fuzzer String
graphqlName =
    Fuzz.map2 (\first rest -> String.fromList (first :: rest))
        firstNameChar
        (Fuzz.listOfLengthBetween 0 6 nameChar)


{-| The first character of a GraphQL name: a letter or `_`. The letters are few
and in both cases, so that the fuzzer meets underscores and changes of case
often.
-}
firstNameChar : Fuzzer Char
firstNameChar =
    Fuzz.oneOfValues [ '_', 'a', 'b', 'X', 'Y' ]


{-| A character after the first one of a GraphQL name: the same letters and `_`,
and digits.
-}
nameChar : Fuzzer Char
nameChar =
    Fuzz.oneOfValues [ '_', 'a', 'b', 'X', 'Y', '0', '1' ]


expectMatch : Regex -> String -> String -> Expect.Expectation
expectMatch regex name normalized =
    if Regex.contains regex normalized then
        Expect.pass

    else
        Expect.fail (name ++ " becomes " ++ normalized)


upperName : Regex
upperName =
    Regex.fromString "^[A-Z][A-Za-z0-9_]*$" |> Maybe.withDefault Regex.never


lowerName : Regex
lowerName =
    Regex.fromString "^[a-z][A-Za-z0-9_]*$" |> Maybe.withDefault Regex.never


{-| The reserved words of Elm, from the parser of the compiler.
-}
elmReservedWords : List String
elmReservedWords =
    [ "if", "then", "else", "case", "of", "let", "in", "type", "module", "where", "import", "exposing", "as", "port", "infix" ]
