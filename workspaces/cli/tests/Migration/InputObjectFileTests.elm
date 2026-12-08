module Migration.InputObjectFileTests exposing (all)

{-| The generator of the module InputObject, old and new.
-}

import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.InputObjectFile as InputObjectFile
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeDefinition)
import GraphqlFuzz
import Migration
import Migration.Legacy.InputObjectFile as Legacy
import ModuleName
import Test exposing (Test, fuzz2)


all : Test
all =
    fuzz2 contextFuzzer
        inputObjectsFuzzer
        "the new generator of InputObject writes the same program as the old one"
    <|
        \context typeDefinitions ->
            Migration.expectSameFiles
                [ Legacy.generate context typeDefinitions ]
                [ InputObjectFile.generate context typeDefinitions ]


{-| A context with one base module or another, with or without a module of
codecs.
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


{-| The names of the input objects. Their fields refer to them, so the input
objects often refer to each other and to themselves.
-}
inputObjectNames : List String
inputObjectNames =
    [ "Alpha", "_beta", "Gamma_" ]


{-| Zero to three input objects, among a type of another kind.
-}
inputObjectsFuzzer : Fuzzer (List TypeDefinition)
inputObjectsFuzzer =
    inputObjectNames
        |> List.map (\name -> Fuzz.maybe (inputObjectFuzzer name))
        |> sequence
        |> Fuzz.map (List.filterMap identity >> (::) (Type.typeDefinition "Color" (Type.EnumType []) Nothing))


sequence : List (Fuzzer a) -> Fuzzer (List a)
sequence =
    List.foldr (Fuzz.map2 (::)) (Fuzz.constant [])


inputObjectFuzzer : String -> Fuzzer TypeDefinition
inputObjectFuzzer name =
    Fuzz.map2 (\fields description -> Type.typeDefinition name (Type.InputObjectType (distinctNames fields)) description)
        (Fuzz.listOfLengthBetween 0 4 fieldFuzzer)
        GraphqlFuzz.descriptionFuzzer


{-| One field for each name, as Elm writes it: a record cannot have the same
field twice, from either generator.
-}
distinctNames : List Type.Field -> List Type.Field
distinctNames =
    List.foldl
        (\field ( seen, kept ) ->
            if List.member (CamelCaseName.normalized field.name) seen then
                ( seen, kept )

            else
                ( CamelCaseName.normalized field.name :: seen, kept ++ [ field ] )
        )
        ( [], [] )
        >> Tuple.second


fieldFuzzer : Fuzzer Type.Field
fieldFuzzer =
    Fuzz.map3 (\name typeRef description -> { name = CamelCaseName.build name, description = description, typeRef = typeRef, args = [] })
        GraphqlFuzz.graphqlNameFuzzer
        (typeReferenceFuzzer 2)
        GraphqlFuzz.descriptionFuzzer


{-| A type of an input value, with lists nested up to the given depth.
-}
typeReferenceFuzzer : Int -> Fuzzer Type.TypeReference
typeReferenceFuzzer depth =
    Fuzz.map2 Type.TypeReference
        (referrableTypeFuzzer depth)
        (Fuzz.oneOfValues [ Type.Nullable, Type.NonNullable ])


referrableTypeFuzzer : Int -> Fuzzer Type.ReferrableType
referrableTypeFuzzer depth =
    let
        leaves : List (Fuzzer Type.ReferrableType)
        leaves =
            [ Fuzz.oneOfValues
                [ Type.Scalar Scalar.String
                , Type.Scalar Scalar.Boolean
                , Type.Scalar Scalar.Int
                , Type.Scalar Scalar.Float
                , Type.Scalar (Scalar.Custom (ClassCaseName.build "Id"))
                , Type.Scalar (Scalar.Custom (ClassCaseName.build "Date_"))
                , Type.Scalar (Scalar.Custom (ClassCaseName.build "dateTime"))
                , Type.EnumRef (ClassCaseName.build "Color")
                ]
            , inputObjectNames
                |> List.map (ClassCaseName.build >> Type.InputObjectRef)
                |> Fuzz.oneOfValues
            ]
    in
    if depth <= 0 then
        Fuzz.oneOf leaves

    else
        Fuzz.oneOf (Fuzz.map Type.List (typeReferenceFuzzer (depth - 1)) :: leaves)
