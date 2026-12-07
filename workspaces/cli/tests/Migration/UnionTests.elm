module Migration.UnionTests exposing (all)

{-| The generator of the modules of unions, old and new.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Union as Union
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import GraphqlFuzz
import Migration
import Migration.Legacy.Union as Legacy
import Test exposing (Test, fuzz3)


all : Test
all =
    fuzz3 contextFuzzer
        (Fuzz.map ClassCaseName.build GraphqlFuzz.graphqlNameFuzzer)
        possibleTypesFuzzer
        "the new generator of unions writes the same program as the old one"
    <|
        \context name possibleTypes ->
            let
                moduleName : List String
                moduleName =
                    context.apiSubmodule ++ [ "Union", ClassCaseName.normalized name ]
            in
            Migration.expectSameFiles
                [ ( moduleName, Legacy.generate context moduleName possibleTypes ) ]
                [ ( moduleName, Union.generate context moduleName possibleTypes ) ]


contextFuzzer : Fuzzer Context
contextFuzzer =
    Fuzz.oneOfValues [ [ "Api" ], [ "My", "Api" ] ]
        |> Fuzz.map (\apiSubmodule -> { stub | apiSubmodule = apiSubmodule })


stub : Context
stub =
    Context.stub


{-| One to four types, one for each Elm name: a record cannot have the same
field twice, from either generator. A union of GraphQL has at least one type,
and with none elm-codegen would write `Fragments` without its type variable,
which it leaves out of an alias when the alias does not use it.
-}
possibleTypesFuzzer : Fuzzer (List ClassCaseName)
possibleTypesFuzzer =
    Fuzz.listOfLengthBetween 1 4 typeNameFuzzer
        |> Fuzz.map distinctNames


distinctNames : List ClassCaseName -> List ClassCaseName
distinctNames =
    List.foldl
        (\name ( seen, kept ) ->
            if List.member (ClassCaseName.normalized name) seen then
                ( seen, kept )

            else
                ( ClassCaseName.normalized name :: seen, kept ++ [ name ] )
        )
        ( [], [] )
        >> Tuple.second


{-| A name, sometimes the one of the query type of the context, whose scope
type is `Graphql.Operation.RootQuery`.
-}
typeNameFuzzer : Fuzzer ClassCaseName
typeNameFuzzer =
    Fuzz.frequency
        [ ( 4, Fuzz.map ClassCaseName.build GraphqlFuzz.graphqlNameFuzzer )
        , ( 1, Fuzz.constant (ClassCaseName.build "RootQueryObject") )
        ]
