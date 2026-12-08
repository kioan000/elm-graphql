module Generator.FieldTypeNameTests exposing (all)

{-| The name of the type of a field that `selectionForField` gets. The library
hashes it into the alias of the field in the query, so a change, even of a
space, changes the queries sent to the server: these values are fixed.
-}

import Expect
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Field as Field
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (ReferrableType, TypeReference(..))
import ModuleName
import Test exposing (Test, describe, test)


all : Test
all =
    describe "Field.typeName"
        [ test "a scalar" <|
            \() ->
                Field.typeName context (nonNullable (Type.Scalar Scalar.String))
                    |> Expect.equal "String"
        , test "the other scalars" <|
            \() ->
                [ Scalar.Boolean, Scalar.Int, Scalar.Float ]
                    |> List.map (Type.Scalar >> nonNullable >> Field.typeName context)
                    |> Expect.equal [ "Bool", "Int", "Float" ]
        , test "a nullable scalar" <|
            \() ->
                Field.typeName context (nullable (Type.Scalar Scalar.String))
                    |> Expect.equal "(Maybe String)"
        , test "a list of nullable enums, without the base module" <|
            \() ->
                Field.typeName context (nonNullable (Type.List (nullable (Type.EnumRef (ClassCaseName.build "episode")))))
                    |> Expect.equal "(List (Maybe Enum.Episode.Episode))"
        , test "a nullable list of lists" <|
            \() ->
                Field.typeName context (nullable (Type.List (nonNullable (Type.List (nonNullable (Type.Scalar Scalar.Int))))))
                    |> Expect.equal "(Maybe (List (List Int)))"
        , test "a custom scalar, from the generated ScalarCodecs" <|
            \() ->
                Field.typeName context (nonNullable (Type.Scalar (Scalar.Custom (ClassCaseName.build "dateTime"))))
                    |> Expect.equal "ScalarCodecs.DateTime"
        , test "a custom scalar, from the module of --scalar-codecs" <|
            \() ->
                Field.typeName { context | scalarCodecsModule = Just (ModuleName.fromList [ "My", "Codecs" ]) }
                    (nullable (Type.Scalar (Scalar.Custom (ClassCaseName.build "ID"))))
                    |> Expect.equal "(Maybe My.Codecs.Id)"
        , test "an object, an interface or a union" <|
            \() ->
                [ Type.ObjectRef "Human", Type.InterfaceRef "Character", Type.UnionRef "SearchResult" ]
                    |> List.map (nonNullable >> Field.typeName context)
                    |> Expect.equal [ "decodesTo", "decodesTo", "decodesTo" ]
        ]


context : Context
context =
    let
        stub : Context
        stub =
            Context.stub
    in
    { stub | apiSubmodule = [ "My", "Api" ] }


nonNullable : ReferrableType -> TypeReference
nonNullable referrableType =
    TypeReference referrableType Type.NonNullable


nullable : ReferrableType -> TypeReference
nullable referrableType =
    TypeReference referrableType Type.Nullable
