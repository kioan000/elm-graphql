module Generator.EnumTests exposing (all)

{-| The documentation of an enum. Markdown reads a list from its spaces and line
breaks: `Elm.withDocumentation` of elm-codegen trims the text, and the items of
the list must still start the same way.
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
