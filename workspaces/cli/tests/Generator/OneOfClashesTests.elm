module Generator.OneOfClashesTests exposing (all)

{-| Schemas with two `@oneOf` fields that would get the same constructor.
-}

import Expect
import Graphql.Generator.OneOfClashes as OneOfClashes
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (DefinableType(..), IsNullable(..), ReferrableType(..), TypeDefinition(..), TypeReference(..))
import Test exposing (Test, describe, test)


all : Test
all =
    describe "clashes between the constructors for @oneOf"
        [ test "an input object named like the input object and the field, without the underscore" <|
            \() ->
                [ definition "SearchInput" (OneOfInputObjectType [ field "SearchInputBox" "box" ])
                , definition "SearchInputBox" (InputObjectType [])
                ]
                    |> OneOfClashes.find
                    |> Expect.equal []
        , test "a record named like a constructor: its type alias is no constructor" <|
            \() ->
                [ definition "SearchInput" (OneOfInputObjectType [ field "SearchInput_Box" "box" ])
                , definition "SearchInput_Box" (InputObjectType [])
                ]
                    |> OneOfClashes.find
                    |> Expect.equal []
        , test "fields of two input objects with @oneOf" <|
            \() ->
                [ definition "Search" (OneOfInputObjectType [ field "Search" "By_Id" ])
                , definition "Search_By" (OneOfInputObjectType [ field "Search" "id" ])
                ]
                    |> OneOfClashes.find
                    |> Expect.equal [ { name = "Search_By_Id", fields = [ "By_Id of Search", "id of Search_By" ] } ]
        ]


definition : String -> DefinableType -> TypeDefinition
definition name definableType =
    TypeDefinition (ClassCaseName.build name) definableType Nothing


field : String -> String -> Type.Field
field inputObjectName fieldName =
    { name = CamelCaseName.build fieldName
    , description = Nothing
    , args = []
    , typeRef = TypeReference (InputObjectRef (ClassCaseName.build inputObjectName)) Nullable
    }
