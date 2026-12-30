module Parser.OneOfTests exposing (all)

{-| `isOneOf` of an input object, with `oneOf` on, the default, and off, with
`--one-of-as-records`.
-}

import Expect
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (DefinableType(..), IsNullable(..), ReferrableType(..), TypeReference(..))
import Json.Decode as Decode
import Test exposing (Test, describe, test)


all : Test
all =
    describe "isOneOf"
        [ test "with oneOf, an input object with @oneOf is a OneOfInputObjectType" <|
            \() ->
                inputObject "true"
                    |> decode { oneOf = True }
                    |> Expect.equal (Ok (OneOfInputObjectType fields))
        , test "with oneOf off (--one-of-as-records), it is an input object like the others" <|
            \() ->
                inputObject "true"
                    |> decode { oneOf = False }
                    |> Expect.equal (Ok (InputObjectType fields))
        , test "with oneOf, an input object without @oneOf stays an InputObjectType" <|
            \() ->
                inputObject "false"
                    |> decode { oneOf = True }
                    |> Expect.equal (Ok (InputObjectType fields))
        , test "a null isOneOf is false" <|
            \() ->
                inputObject "null"
                    |> decode { oneOf = True }
                    |> Expect.equal (Ok (InputObjectType fields))
        , test "an introspection result without isOneOf, from an older query, counts as without @oneOf" <|
            \() ->
                withoutIsOneOf
                    |> decode { oneOf = True }
                    |> Expect.equal (Ok (InputObjectType fields))
        ]


decode : { oneOf : Bool } -> String -> Result String DefinableType
decode options json =
    Decode.decodeString (Type.decoder options) json
        |> Result.map (\(Type.TypeDefinition _ definableType _) -> definableType)
        |> Result.mapError Decode.errorToString


inputObject : String -> String
inputObject isOneOf =
    """{ "kind": "INPUT_OBJECT", "name": "ShapeFilter", "isOneOf": """ ++ isOneOf ++ """, "inputFields": [ """ ++ nameField ++ """ ] }"""


withoutIsOneOf : String
withoutIsOneOf =
    """{ "kind": "INPUT_OBJECT", "name": "ShapeFilter", "inputFields": [ """ ++ nameField ++ """ ] }"""


nameField : String
nameField =
    """{ "name": "name", "description": null, "type": { "kind": "SCALAR", "name": "String", "ofType": null }, "defaultValue": null }"""


fields : List Type.Field
fields =
    [ { name = CamelCaseName.build "name"
      , description = Nothing
      , typeRef = TypeReference (Scalar Scalar.String) Nullable
      , args = []
      }
    ]
