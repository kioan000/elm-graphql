module Migration.ScopeDefinitionsTests exposing (all)

{-| The generator of the modules of scopes, old and new.
-}

import Fuzz
import Graphql.Generator.ScopeDefinitions as ScopeDefinitions
import GraphqlFuzz
import Migration
import Migration.Legacy.ScopeDefinitions as Legacy
import Test exposing (Test, fuzz)


all : Test
all =
    fuzz (Fuzz.listOfLengthBetween 0 6 GraphqlFuzz.typeDefinitionFuzzer) "the new generator of scopes writes the same programs as the old one" <|
        \typeDefinitions ->
            Migration.expectSameFiles
                (Legacy.generate [ "Api" ] typeDefinitions)
                (ScopeDefinitions.generate [ "Api" ] typeDefinitions)
