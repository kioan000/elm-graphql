module GraphqlFuzz exposing (descriptionFuzzer, enumValueFuzzer, fieldsFuzzer, graphqlNameFuzzer, typeDefinitionFuzzer)

{-| Fuzzers of the pieces of a GraphQL schema, for the tests of the generator.
Each one is small on purpose: few letters, short lists. A fuzzer finds more
when the same characters and names come back often.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (EnumValue, TypeDefinition(..))
import String.Extra


{-| A GraphQL name: a first character, then up to six more.
-}
graphqlNameFuzzer : Fuzzer String
graphqlNameFuzzer =
    Fuzz.map2 (\first rest -> String.fromList (first :: rest))
        firstNameCharFuzzer
        (nameCharFuzzer |> Fuzz.listOfLengthBetween 0 6)


{-| The first character of a GraphQL name: a letter or `_`. The letters are few
and in both cases, so that the fuzzer meets underscores and changes of case
often.
-}
firstNameCharFuzzer : Fuzzer Char
firstNameCharFuzzer =
    Fuzz.oneOfValues [ '_', 'a', 'b', 'X', 'Y' ]


{-| A character after the first one of a GraphQL name: the same letters and `_`,
and digits.
-}
nameCharFuzzer : Fuzzer Char
nameCharFuzzer =
    Fuzz.oneOfValues [ '_', 'a', 'b', 'X', 'Y', '0', '1' ]


{-| The description of a type, a field or a value, which may be missing: up to
twenty characters of `descriptionCharFuzzer`.
-}
descriptionFuzzer : Fuzzer (Maybe String)
descriptionFuzzer =
    descriptionCharFuzzer
        |> Fuzz.listOfLengthBetween 0 20
        |> Fuzz.map String.fromList
        |> Fuzz.maybe


{-| A character of a description: letters, spaces, line breaks and the
punctuation of Markdown, with `{`, `-` and `}`, which can open or close a
comment.
-}
descriptionCharFuzzer : Fuzzer Char
descriptionCharFuzzer =
    Fuzz.oneOfValues [ '{', '-', '}', 'a', 'B', ' ', '\n', '.', ',', '_', '*', '`', '"', '\\', '<', '>', '[', ']' ]


{-| A value of an enum: a name and a description.
-}
enumValueFuzzer : Fuzzer EnumValue
enumValueFuzzer =
    Fuzz.map2 (\name valueDescription -> { name = ClassCaseName.build name, description = valueDescription })
        graphqlNameFuzzer
        descriptionFuzzer


{-| A type of a schema: a name, a kind and a description. Its fields, values
and members are empty: the fuzzers of the tests that need them add them.
-}
typeDefinitionFuzzer : Fuzzer TypeDefinition
typeDefinitionFuzzer =
    Fuzz.map3 TypeDefinition
        (Fuzz.map ClassCaseName.build graphqlNameFuzzer)
        definableTypeFuzzer
        descriptionFuzzer


{-| A kind of type, with nothing in it.
-}
definableTypeFuzzer : Fuzzer Type.DefinableType
definableTypeFuzzer =
    Fuzz.oneOfValues
        [ Type.ScalarType
        , Type.ObjectType [] []
        , Type.InterfaceType [] []
        , Type.UnionType []
        , Type.EnumType []
        , Type.InputObjectType []
        ]


{-| Zero to four fields of an object: random names, sometimes reserved words of
Elm, types of every kind, among them `RootQueryObject`, the query type of
`Graphql.Generator.Context.stub`, and zero to three arguments.
-}
fieldsFuzzer : Fuzzer (List Type.Field)
fieldsFuzzer =
    Fuzz.listOfLengthBetween 0 4 fieldFuzzer
        |> Fuzz.map distinctFields


{-| One field for each Elm name and for each name of the types of its
arguments: two of them would clash in the module, from either generator.

A field with arguments whose name does not start with a letter, such as `_0`,
gives the types of its arguments a name that is not valid, `0OptionalArguments`,
from either generator: a known problem of the generator, outside the move to
elm-codegen. Those fields are left out.

-}
distinctFields : List Type.Field -> List Type.Field
distinctFields =
    List.filter (\field -> field.args == [] || startsWithLetter (String.Extra.classify (CamelCaseName.raw field.name)))
        >> distinctBy (\field -> [ CamelCaseName.normalized field.name, String.Extra.classify (CamelCaseName.raw field.name) ])


startsWithLetter : String -> Bool
startsWithLetter name =
    String.uncons name
        |> Maybe.map (Tuple.first >> Char.isAlpha)
        |> Maybe.withDefault False


distinctBy : (a -> List String) -> List a -> List a
distinctBy keys =
    List.foldl
        (\item ( seen, kept ) ->
            if List.any (\key -> List.member key seen) (keys item) then
                ( seen, kept )

            else
                ( keys item ++ seen, kept ++ [ item ] )
        )
        ( [], [] )
        >> Tuple.second


fieldFuzzer : Fuzzer Type.Field
fieldFuzzer =
    Fuzz.map4 (\name description typeRef args -> { name = CamelCaseName.build name, description = description, typeRef = typeRef, args = args })
        nameFuzzer
        descriptionFuzzer
        (outputTypeFuzzer 2)
        (Fuzz.listOfLengthBetween 0 3 argFuzzer |> Fuzz.map (distinctBy (\arg -> [ CamelCaseName.normalized arg.name ])))


{-| A name, sometimes a reserved word of Elm, which the generator renames.
-}
nameFuzzer : Fuzzer String
nameFuzzer =
    Fuzz.frequency
        [ ( 4, graphqlNameFuzzer )
        , ( 1, Fuzz.oneOfValues [ "type", "in", "module" ] )
        ]


argFuzzer : Fuzzer Type.Arg
argFuzzer =
    Fuzz.map3 (\name description typeRef -> { name = CamelCaseName.build name, description = description, typeRef = typeRef })
        nameFuzzer
        descriptionFuzzer
        (inputTypeFuzzer 2)


nullableFuzzer : Fuzzer Type.IsNullable
nullableFuzzer =
    Fuzz.oneOfValues [ Type.Nullable, Type.NonNullable ]


{-| The type of a field, with lists nested up to the given depth.
-}
outputTypeFuzzer : Int -> Fuzzer Type.TypeReference
outputTypeFuzzer depth =
    Fuzz.map2 Type.TypeReference (nested outputTypeFuzzer depth (scalarFuzzer :: compositeFuzzer)) nullableFuzzer


{-| The type of an argument, with lists nested up to the given depth.
-}
inputTypeFuzzer : Int -> Fuzzer Type.TypeReference
inputTypeFuzzer depth =
    Fuzz.map2 Type.TypeReference (nested inputTypeFuzzer depth [ scalarFuzzer, inputObjectFuzzer ]) nullableFuzzer


nested : (Int -> Fuzzer Type.TypeReference) -> Int -> List (Fuzzer Type.ReferrableType) -> Fuzzer Type.ReferrableType
nested typeFuzzer depth leaves =
    if depth <= 0 then
        Fuzz.oneOf leaves

    else
        Fuzz.oneOf (Fuzz.map Type.List (typeFuzzer (depth - 1)) :: leaves)


scalarFuzzer : Fuzzer Type.ReferrableType
scalarFuzzer =
    Fuzz.oneOfValues
        [ Type.Scalar Scalar.String
        , Type.Scalar Scalar.Boolean
        , Type.Scalar Scalar.Int
        , Type.Scalar Scalar.Float
        , Type.Scalar (Scalar.Custom (ClassCaseName.build "Id"))
        , Type.Scalar (Scalar.Custom (ClassCaseName.build "dateTime"))
        , Type.EnumRef (ClassCaseName.build "Color")
        , Type.EnumRef (ClassCaseName.build "episode_")
        ]


compositeFuzzer : List (Fuzzer Type.ReferrableType)
compositeFuzzer =
    [ Fuzz.oneOfValues
        [ Type.ObjectRef "Human"
        , Type.ObjectRef "pageInfo"
        , Type.InterfaceRef "Character"
        , Type.UnionRef "SearchResult"
        , Type.ObjectRef "RootQueryObject"
        ]
    ]


inputObjectFuzzer : Fuzzer Type.ReferrableType
inputObjectFuzzer =
    Fuzz.oneOfValues
        [ Type.InputObjectRef (ClassCaseName.build "IssueOrder")
        , Type.InputObjectRef (ClassCaseName.build "_filter")
        ]
