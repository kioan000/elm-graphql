module OneOfTests exposing (all)

{-| The input objects with `@oneOf`, generated from `schemas/one-of.gql` as
custom types: the document that a mutation sends has the one field that is set.
-}

import Expect
import Graphql.Document
import Graphql.OptionalArgument exposing (OptionalArgument(..))
import OneOfDefault.Enum.ShapeKind exposing (ShapeKind(..))
import OneOfDefault.InputObject exposing (SearchInput(..), SearchInputBy(..), ShapeFilter(..), ShapeInput(..), buildSearchInput_Tree)
import OneOfDefault.Mutation
import OneOfDefault.Query
import OneOfDefault.Scalar
import Test exposing (Test, describe, test)


all : Test
all =
    describe "input objects with @oneOf"
        [ test "a scalar field" <|
            \() ->
                createShape (ShapeInput_Square 2.5)
                    |> Expect.equal "{square: 2.5}"
        , test "an input object, which refers back to the @oneOf one" <|
            \() ->
                createShape
                    (ShapeInput_Circle
                        { radius = 1.5
                        , center = Present { x = 0.5, y = -1.5 }
                        , inside = Present (ShapeInput_Kind Triangle)
                        }
                    )
                    |> Expect.equal "{circle: {radius: 1.5, center: {x: 0.5, y: -1.5}, inside: {kind: TRIANGLE}}}"
        , test "a list of the same input object" <|
            \() ->
                createShape (ShapeInput_Group [ ShapeInput_Square 0.5, ShapeInput_Type "dot" ])
                    |> Expect.equal "{group: [{square: 0.5}, {type: \"dot\"}]}"
        , test "a list whose items can be null" <|
            \() ->
                createShape (ShapeInput_Labels [ Just "a", Nothing ])
                    |> Expect.equal "{labels: [\"a\", null]}"
        , test "a custom scalar, in an optional argument" <|
            \() ->
                OneOfDefault.Mutation.createShapes
                    (\optionals -> { optionals | filter = Present (ShapeFilter_Id (OneOfDefault.Scalar.Id "7")) })
                    { shapes = [] }
                    |> Graphql.Document.serializeMutation
                    |> argument "filter"
                    |> Expect.equal "{id: \"7\"}"
        , test "a custom scalar that the schema declares" <|
            \() ->
                OneOfDefault.Query.shapes
                    (\optionals -> { optionals | filter = Present (ShapeFilter_CreatedAt (OneOfDefault.Scalar.DateTime "2026-12-08T10:00:00Z")) })
                    |> Graphql.Document.serializeQuery
                    |> argument "filter"
                    |> Expect.equal "{createdAt: \"2026-12-08T10:00:00Z\"}"
        , test "an input object named like the input object and the field that take it" <|
            \() ->
                search (SearchInput_Circle { radius = 1.5 })
                    |> Expect.equal "{circle: {radius: 1.5}}"
        , test "an input object named like the constructor that takes it" <|
            \() ->
                search (SearchInput_Box { side = 2 })
                    |> Expect.equal "{box: {side: 2}}"
        , test "an input object named like the constructor that takes it, which refers to itself" <|
            \() ->
                search
                    (SearchInput_Tree
                        (buildSearchInput_Tree { name = "a" }
                            (\optionals -> { optionals | children = Present [ buildSearchInput_Tree { name = "b" } identity ] })
                        )
                    )
                    |> Expect.equal "{tree: {name: \"a\", children: [{name: \"b\"}]}}"
        , test "two fields whose names, after those of their input objects, have the same letters" <|
            \() ->
                [ SearchInput_ById (OneOfDefault.Scalar.Id "7"), SearchInput_By (SearchInputBy_Id (OneOfDefault.Scalar.Id "7")) ]
                    |> List.map search
                    |> Expect.equal [ "{byId: \"7\"}", "{by: {id: \"7\"}}" ]
        ]


{-| The `input` argument of the query `search`, as it appears in the document.
-}
search : SearchInput -> String
search input =
    OneOfDefault.Query.search { input = input }
        |> Graphql.Document.serializeQuery
        |> argument "input"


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
