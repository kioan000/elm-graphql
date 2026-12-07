module Generator.DocCommentTests exposing (all)

import Expect
import Graphql.Generator.DocComment as DocComment
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type
import Test exposing (Test, describe, test)


all : Test
all =
    describe "the documentation of a field"
        [ test "field with no args" <|
            \() ->
                { name = CamelCaseName.build "human"
                , description = Just "A human in the star wars universe."
                , typeRef = Type.TypeReference (Type.InterfaceRef "Human") Type.NonNullable
                , args = []
                }
                    |> DocComment.fieldDocumentation
                    |> Expect.equal (Just """ A human in the star wars universe.""")
        , test "field with arg" <|
            \() ->
                { name = CamelCaseName.build "human"
                , description = Just "A human in the star wars universe."
                , typeRef = Type.TypeReference (Type.InterfaceRef "Human") Type.NonNullable
                , args =
                    [ { name = CamelCaseName.build "id"
                      , description = Just "The human's id."
                      , typeRef = Type.TypeReference (Type.Scalar Scalar.String) Type.NonNullable
                      }
                    ]
                }
                    |> DocComment.fieldDocumentation
                    |> Expect.equal (Just """ A human in the star wars universe.

- id - The human's id.
""")
        , test "the braces of comment delimiters in descriptions become HTML entities" <|
            \() ->
                { name = CamelCaseName.build "human"
                , description = Just "Code like {- this -}."
                , typeRef = Type.TypeReference (Type.InterfaceRef "Human") Type.NonNullable
                , args =
                    [ { name = CamelCaseName.build "id"
                      , description = Just "Ends a comment: -}"
                      , typeRef = Type.TypeReference (Type.Scalar Scalar.String) Type.NonNullable
                      }
                    ]
                }
                    |> DocComment.fieldDocumentation
                    |> Expect.equal (Just """ Code like &#123;- this -&#125;.

- id - Ends a comment: -&#125;
""")
        , test "field with arg with no description" <|
            \() ->
                { name = CamelCaseName.build "human"
                , description = Just "A human in the star wars universe."
                , typeRef = Type.TypeReference (Type.InterfaceRef "Human") Type.NonNullable
                , args =
                    [ { name = CamelCaseName.build "id"
                      , description = Nothing
                      , typeRef = Type.TypeReference (Type.Scalar Scalar.String) Type.NonNullable
                      }
                    ]
                }
                    |> DocComment.fieldDocumentation
                    |> Expect.equal (Just """ A human in the star wars universe.""")
        , test "field with no field description but with arg description" <|
            \() ->
                { name = CamelCaseName.build "human"
                , description = Nothing
                , typeRef = Type.TypeReference (Type.InterfaceRef "Human") Type.NonNullable
                , args =
                    [ { name = CamelCaseName.build "id"
                      , description = Just "The human's id."
                      , typeRef = Type.TypeReference (Type.Scalar Scalar.String) Type.NonNullable
                      }
                    ]
                }
                    |> DocComment.fieldDocumentation
                    |> Expect.equal (Just """

- id - The human's id.
""")
        ]
