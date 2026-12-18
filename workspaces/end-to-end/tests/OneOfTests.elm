module OneOfTests exposing (all)

{-| The input objects of `@oneOf`, generated from `schemas/one-of.gql` as
custom types: the document that a mutation sends has the one field that is set.
-}

import Expect
import Graphql.Document
import Graphql.OptionalArgument exposing (OptionalArgument(..))
import OneOfDefault.Enum.ShapeKind exposing (ShapeKind(..))
import OneOfDefault.InputObject exposing (ShapeFilter(..), ShapeInput(..))
import OneOfDefault.Mutation
import OneOfDefault.Query
import OneOfDefault.Scalar
import Test exposing (Test, describe, test)


all : Test
all =
    describe "input objects of @oneOf"
        [ test "a scalar field" <|
            \() ->
                createShape (ShapeInputSquare 2.5)
                    |> Expect.equal "{square: 2.5}"
        , test "an input object, which refers back to the @oneOf one" <|
            \() ->
                createShape
                    (ShapeInputCircle
                        { radius = 1.5
                        , center = Present { x = 0.5, y = -1.5 }
                        , inside = Present (ShapeInputKind Triangle)
                        }
                    )
                    |> Expect.equal "{circle: {radius: 1.5, center: {x: 0.5, y: -1.5}, inside: {kind: TRIANGLE}}}"
        , test "a list of the same input object" <|
            \() ->
                createShape (ShapeInputGroup [ ShapeInputSquare 0.5, ShapeInputType "dot" ])
                    |> Expect.equal "{group: [{square: 0.5}, {type: \"dot\"}]}"
        , test "a list whose items can be null" <|
            \() ->
                createShape (ShapeInputLabels [ Just "a", Nothing ])
                    |> Expect.equal "{labels: [\"a\", null]}"
        , test "a custom scalar, in an optional argument" <|
            \() ->
                OneOfDefault.Mutation.createShapes
                    (\optionals -> { optionals | filter = Present (ShapeFilterId (OneOfDefault.Scalar.Id "7")) })
                    { shapes = [] }
                    |> Graphql.Document.serializeMutation
                    |> argument "filter"
                    |> Expect.equal "{id: \"7\"}"
        , test "a custom scalar that the schema declares" <|
            \() ->
                OneOfDefault.Query.shapes
                    (\optionals -> { optionals | filter = Present (ShapeFilterCreatedAt (OneOfDefault.Scalar.DateTime "2026-12-08T10:00:00Z")) })
                    |> Graphql.Document.serializeQuery
                    |> argument "filter"
                    |> Expect.equal "{createdAt: \"2026-12-08T10:00:00Z\"}"
        ]


{-| The argument `shape` of the mutation `createShape`, as the document writes it.
-}
createShape : ShapeInput -> String
createShape shape =
    OneOfDefault.Mutation.createShape { shape = shape }
        |> Graphql.Document.serializeMutation
        |> argument "shape"


{-| The value of an argument in a document: what follows `name:`, up to the
end of the arguments or the next one.
-}
argument : String -> String -> String
argument name document =
    case String.split (name ++ ": ") document of
        _ :: after :: _ ->
            valueAt 0 "" (String.toList after)

        _ ->
            "no argument " ++ name ++ " in " ++ document


{-| The characters of a value, up to the comma or the parenthesis that ends it
outside brackets and braces.
-}
valueAt : Int -> String -> List Char -> String
valueAt depth value characters =
    case characters of
        [] ->
            value

        c :: rest ->
            if depth == 0 && (c == ')' || c == ',') then
                value

            else if c == '{' || c == '[' then
                valueAt (depth + 1) (value ++ String.fromChar c) rest

            else if c == '}' || c == ']' then
                valueAt (depth - 1) (value ++ String.fromChar c) rest

            else
                valueAt depth (value ++ String.fromChar c) rest
