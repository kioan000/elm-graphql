module Migration.ScalarTests exposing (all)

{-| The generator of the module Scalar, old and new.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Scalar as Scalar
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))
import GraphqlFuzz
import Migration
import Migration.Legacy.Scalar as Legacy
import Test exposing (Test, fuzz2)


all : Test
all =
    fuzz2 contextFuzzer
        (Fuzz.listOfLengthBetween 0 6 typeDefinitionFuzzer)
        "the new generator of Scalar writes the same program as the old one"
    <|
        \context typeDefinitions ->
            let
                distinct : List TypeDefinition
                distinct =
                    distinctNames typeDefinitions
            in
            Migration.expectSameFiles
                [ Legacy.generate context.apiSubmodule distinct ]
                [ Scalar.generate context.apiSubmodule distinct ]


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


{-| One type for each name, as Elm writes it. Two types with the same name give
code that does not compile, from the old generator and from the new one: the
types of `Codecs` repeat. A schema cannot have two types with the same name, but
two names can become the same in Elm (`a` and `A`): that is a known problem of
the generator, outside the move to elm-codegen.
-}
distinctNames : List TypeDefinition -> List TypeDefinition
distinctNames =
    List.foldl
        (\((TypeDefinition name _ _) as definition) ( seen, kept ) ->
            if List.member (ClassCaseName.normalized name) seen then
                ( seen, kept )

            else
                ( ClassCaseName.normalized name :: seen, kept ++ [ definition ] )
        )
        ( [], [] )
        >> Tuple.second
