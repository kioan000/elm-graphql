module Migration.ObjectTests exposing (all)

{-| The generator of the modules of objects, with their fields, old and new.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Object as Object
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type
import GraphqlFuzz
import Migration
import Migration.Legacy.Object as Legacy
import ModuleName
import String.Extra
import Test exposing (Test, fuzz3)


all : Test
all =
    fuzz3 contextFuzzer
        (Fuzz.map ClassCaseName.build GraphqlFuzz.graphqlNameFuzzer)
        (Fuzz.listOfLengthBetween 0 4 fieldFuzzer |> Fuzz.map distinctFields)
        "the new generator of objects writes the same program as the old one"
    <|
        \context name fields ->
            let
                moduleName : List String
                moduleName =
                    context.apiSubmodule ++ [ "Object", ClassCaseName.normalized name ]
            in
            Migration.expectSameFiles
                [ ( moduleName, Legacy.generate context name moduleName fields ) ]
                [ ( moduleName, Object.generate context name moduleName fields ) ]


{-| A context with one base module or another, with or without a module of
codecs. Its query type is `RootQueryObject`, which a field can have.
-}
contextFuzzer : Fuzzer Context
contextFuzzer =
    Fuzz.map2
        (\apiSubmodule codecs ->
            { stub | apiSubmodule = apiSubmodule, scalarCodecsModule = Maybe.map ModuleName.fromList codecs }
        )
        (Fuzz.oneOfValues [ [ "Api" ], [ "My", "Api" ] ])
        (Fuzz.oneOfValues [ Nothing, Just [ "CustomScalarCodecs" ] ])


stub : Context
stub =
    Context.stub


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
        GraphqlFuzz.descriptionFuzzer
        (outputTypeFuzzer 2)
        (Fuzz.listOfLengthBetween 0 3 argFuzzer |> Fuzz.map (distinctBy (\arg -> [ CamelCaseName.normalized arg.name ])))


{-| A name, sometimes a reserved word of Elm, which the generator renames.
-}
nameFuzzer : Fuzzer String
nameFuzzer =
    Fuzz.frequency
        [ ( 4, GraphqlFuzz.graphqlNameFuzzer )
        , ( 1, Fuzz.oneOfValues [ "type", "in", "module" ] )
        ]


argFuzzer : Fuzzer Type.Arg
argFuzzer =
    Fuzz.map3 (\name description typeRef -> { name = CamelCaseName.build name, description = description, typeRef = typeRef })
        nameFuzzer
        GraphqlFuzz.descriptionFuzzer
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
