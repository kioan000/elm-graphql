module Generator.EnumTests exposing (all)

{-| What the migration tests cannot see: `ElmApi.Compare` ignores the spaces and
line breaks of documentation, but Markdown reads a list from them.
-}

import Expect
import Graphql.Generator.Enum as Enum
import Graphql.Parser.ClassCaseName as ClassCaseName
import Test exposing (Test, describe, test)


all : Test
all =
    describe "Enum.generate"
        [ test "with no description, the descriptions of the values make one list" <|
            \() ->
                Enum.generate (ClassCaseName.build "Language")
                    [ "Api", "Enum", "Language" ]
                    [ { name = ClassCaseName.build "NO", description = Just "Norwegian" }
                    , { name = ClassCaseName.build "ES", description = Just "Spanish" }
                    ]
                    Nothing
                    |> String.contains "{-| - No - Norwegian\n- Es - Spanish\n-}"
                    |> Expect.equal True
        , test "with a description, the list follows it" <|
            \() ->
                Enum.generate (ClassCaseName.build "Language")
                    [ "Api", "Enum", "Language" ]
                    [ { name = ClassCaseName.build "NO", description = Just "Norwegian" }
                    , { name = ClassCaseName.build "ES", description = Just "Spanish" }
                    ]
                    (Just "A language.")
                    |> String.contains "{-| A language.\n\n- No - Norwegian\n- Es - Spanish\n-}"
                    |> Expect.equal True
        ]
