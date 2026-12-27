module Generator.InterfaceTests exposing (all)

{-| The fragments of an interface, with and without types that implement it.
-}

import Dict exposing (Dict)
import Expect
import Graphql.Generator.Group as Group
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeDefinition(..), TypeReference(..))
import Test exposing (Test, describe, test)


all : Test
all =
    describe "the module of an interface"
        [ test "that a type implements: it has the fragments" <|
            \() ->
                generate [ empty, implementor ]
                    |> Expect.all
                        [ expectContains True "type alias Fragments decodesTo ="
                        , expectContains True "fragments :"
                        , expectContains True "maybeFragments :"
                        , expectContains True "id :"
                        ]
        , test "that no type implements: it has its fields, and no fragments" <|
            \() ->
                generate [ empty ]
                    |> Expect.all
                        [ expectContains False "Fragments"
                        , expectContains False "fragments"
                        , expectContains True "id :"
                        ]
        ]


{-| The text of the module of the interface `Empty`, from all the types of a
schema.
-}
generate : List TypeDefinition -> String
generate typeDefinitions =
    let
        files : Dict String String
        files =
            Group.sortedIntrospectionData typeDefinitions "Query" Nothing Nothing
                |> Group.generateFiles { apiSubmodule = [ "Api" ], scalarCodecsModule = Nothing }
    in
    Dict.get "Api/Interface/Empty.elm" files
        |> Maybe.withDefault ""


empty : TypeDefinition
empty =
    TypeDefinition (ClassCaseName.build "Empty") (Type.InterfaceType [ id ] []) Nothing


implementor : TypeDefinition
implementor =
    TypeDefinition (ClassCaseName.build "Human") (Type.ObjectType [ id ] [ ClassCaseName.build "Empty" ]) Nothing


id : Type.Field
id =
    { name = CamelCaseName.build "id"
    , description = Nothing
    , typeRef = TypeReference (Type.Scalar Scalar.String) Type.Nullable
    , args = []
    }


expectContains : Bool -> String -> String -> Expect.Expectation
expectContains expected part text =
    if String.contains part text == expected then
        Expect.pass

    else if expected then
        Expect.fail ("Expected `" ++ part ++ "` in:\n" ++ text)

    else
        Expect.fail ("Did not expect `" ++ part ++ "` in:\n" ++ text)
