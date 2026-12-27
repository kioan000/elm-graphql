module Generator.ModuleDocumentationTests exposing (all)

{-| The documentation of the generated modules: what they expose, in groups.
-}

import Dict
import Expect
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Enum as Enum
import Graphql.Generator.InputObjectFile as InputObjectFile
import Graphql.Generator.Interface as Interface
import Graphql.Generator.Mutation as Mutation
import Graphql.Generator.Object as Object
import Graphql.Generator.Query as Query
import Graphql.Generator.Scalar as Scalar
import Graphql.Generator.Union as Union
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeDefinition(..), TypeReference(..))
import Test exposing (Test, describe, test)


all : Test
all =
    describe "the documentation of the generated modules"
        [ test "an enum: the type and its values, then the conversions" <|
            \() ->
                Enum.generate (ClassCaseName.build "Episode") [ "Api", "Enum", "Episode" ] [ { name = ClassCaseName.build "JEDI", description = Nothing } ] Nothing
                    |> expectDocumentation """
@docs Episode, list
@docs decoder, toString, fromString
"""
        , test "the scalars: the types, then the codecs" <|
            \() ->
                Scalar.generate [ "Api" ] [ TypeDefinition (ClassCaseName.build "Id") Type.ScalarType Nothing, TypeDefinition (ClassCaseName.build "Date") Type.ScalarType Nothing ]
                    |> Tuple.second
                    |> expectDocumentation """
# Types

@docs Id, Date

# Codecs

@docs Codecs, defaultCodecs, defineCodecs, unwrapCodecs, unwrapEncoder
"""
        , test "the input objects: a section for each one" <|
            \() ->
                InputObjectFile.generate context
                    [ TypeDefinition (ClassCaseName.build "Filter") (Type.InputObjectType [ field "first" (TypeReference (Type.Scalar Scalar.Int) Type.NonNullable), field "after" (TypeReference (Type.Scalar Scalar.String) Type.Nullable) ]) Nothing
                    , TypeDefinition (ClassCaseName.build "Order") (Type.InputObjectType [ field "field" (TypeReference (Type.Scalar Scalar.String) Type.Nullable) ]) Nothing
                    ]
                    |> Tuple.second
                    |> expectDocumentation """
# Filter

@docs Filter, buildFilter, FilterRequiredFields, FilterOptionalFields, encodeFilter

# Order

@docs Order, buildOrder, OrderOptionalFields, encodeOrder
"""
        , test "a union: its fragments" <|
            \() ->
                Union.generate context [ "Api", "Union", "SearchResult" ] [ ClassCaseName.build "Human" ]
                    |> expectDocumentation """
The fragments of the union `SearchResult`.

@docs Fragments, fragments, maybeFragments
"""
        , test "an object: a line for each field, with the types of its arguments" <|
            \() ->
                Object.generate context (ClassCaseName.build "Human") [ "Api", "Object", "Human" ] fields
                    |> expectDocumentation """
The fields of the object `Human`.

@docs name
@docs friends, FriendsRequiredArguments, FriendsOptionalArguments
"""
        , test "the query type" <|
            \() ->
                Query.generate context [ "Api", "Query" ] fields
                    |> expectDocumentation """
The fields of the query type.

@docs name
@docs friends, FriendsRequiredArguments, FriendsOptionalArguments
"""
        , test "the mutation type" <|
            \() ->
                Mutation.generate { context | mutation = Just (ClassCaseName.build "Mutation") } [ "Api", "Mutation" ] fields
                    |> expectDocumentation """
The fields of the mutation type.

@docs name
@docs friends, FriendsRequiredArguments, FriendsOptionalArguments
"""
        , test "an interface: its fragments, then its fields" <|
            \() ->
                Interface.generate { context | interfaces = Dict.singleton "Character" [ TypeDefinition (ClassCaseName.build "Human") (Type.ObjectType [] []) Nothing ] } "Character" [ "Api", "Interface", "Character" ] fields
                    |> expectDocumentation """
The fragments and the fields of the interface `Character`.

# Fragments

@docs Fragments, fragments, maybeFragments

# Fields

@docs name
@docs friends, FriendsRequiredArguments, FriendsOptionalArguments
"""
        , test "an interface without fields: no section of fields" <|
            \() ->
                Interface.generate { context | interfaces = Dict.singleton "Node" [ TypeDefinition (ClassCaseName.build "Human") (Type.ObjectType [] []) Nothing ] } "Node" [ "Api", "Interface", "Node" ] []
                    |> expectDocumentation """
The fragments and the fields of the interface `Node`.

# Fragments

@docs Fragments, fragments, maybeFragments
"""
        , test "an interface that no type implements: no section of fragments" <|
            \() ->
                Interface.generate { context | interfaces = Dict.singleton "Empty" [] } "Empty" [ "Api", "Interface", "Empty" ] fields
                    |> expectDocumentation """
The fields of the interface `Empty`.

# Fields

@docs name
@docs friends, FriendsRequiredArguments, FriendsOptionalArguments
"""
        ]


context : Context
context =
    Context.stub


field : String -> TypeReference -> Type.Field
field name typeRef =
    { name = CamelCaseName.build name, description = Nothing, typeRef = typeRef, args = [] }


{-| A field without arguments, and one with a required and an optional
argument.
-}
fields : List Type.Field
fields =
    [ field "name" (TypeReference (Type.Scalar Scalar.String) Type.NonNullable)
    , { name = CamelCaseName.build "friends"
      , description = Nothing
      , typeRef = TypeReference (Type.List (TypeReference (Type.ObjectRef "Human") Type.NonNullable)) Type.NonNullable
      , args =
            [ { name = CamelCaseName.build "id", description = Nothing, typeRef = TypeReference (Type.Scalar Scalar.String) Type.NonNullable }
            , { name = CamelCaseName.build "first", description = Nothing, typeRef = TypeReference (Type.Scalar Scalar.Int) Type.Nullable }
            ]
      }
    ]


{-| The text between `{-|` and `-}` of the documentation of the module, as the
generator writes it, before elm-format.
-}
expectDocumentation : String -> String -> Expect.Expectation
expectDocumentation expected text =
    case String.split "{-|" text of
        _ :: afterOpening :: _ ->
            afterOpening
                |> String.split "-}"
                |> List.head
                |> Maybe.withDefault ""
                |> Expect.equal expected

        _ ->
            Expect.fail ("No documentation in:\n" ++ text)
