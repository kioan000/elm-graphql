module Migration.InterfaceTests exposing (all)

{-| The generator of the modules of interfaces, old and new.
-}

import Dict
import Fuzz exposing (Fuzzer)
import Graphql.Generator.Context as Context exposing (Context)
import Graphql.Generator.Interface as Interface
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))
import GraphqlFuzz
import Migration
import Migration.Legacy.Interface as Legacy
import ModuleName
import Test exposing (Test, fuzz3)


all : Test
all =
    fuzz3 (Fuzz.pair contextFuzzer GraphqlFuzz.graphqlNameFuzzer)
        implementorsFuzzer
        GraphqlFuzz.fieldsFuzzer
        "the new generator of interfaces writes the same program as the old one"
    <|
        \( baseContext, name ) implementors fields ->
            let
                context : Context
                context =
                    { baseContext | interfaces = Dict.singleton name implementors }

                moduleName : List String
                moduleName =
                    context.apiSubmodule ++ [ "Interface", ClassCaseName.normalized (ClassCaseName.build name) ]
            in
            Migration.expectSameFiles
                [ ( moduleName, Legacy.generate context name moduleName fields ) ]
                [ ( moduleName, Interface.generate context name moduleName fields ) ]


{-| A context with one base module or another, with or without a module of
codecs. Its query type is `RootQueryObject`, which a field or an implementor
can have.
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


{-| One to four objects or interfaces that implement the interface, one for each
Elm name: a record cannot have the same field twice, from either generator.

With none, both generators write `type alias Fragments decodesTo = {}`, or
elm-codegen the alias without its type variable, which is not valid Elm: a
problem of the generator, outside the move to elm-codegen.

-}
implementorsFuzzer : Fuzzer (List TypeDefinition)
implementorsFuzzer =
    Fuzz.listOfLengthBetween 1 4 implementorFuzzer
        |> Fuzz.map distinctImplementors


implementorFuzzer : Fuzzer TypeDefinition
implementorFuzzer =
    Fuzz.map2 (\name definableType -> TypeDefinition (ClassCaseName.build name) definableType Nothing)
        (Fuzz.frequency
            [ ( 4, GraphqlFuzz.graphqlNameFuzzer )
            , ( 1, Fuzz.constant "RootQueryObject" )
            ]
        )
        (Fuzz.oneOfValues [ Type.ObjectType [] [], Type.InterfaceType [] [] ])


distinctImplementors : List TypeDefinition -> List TypeDefinition
distinctImplementors =
    List.foldl
        (\((TypeDefinition name _ _) as implementor) ( seen, kept ) ->
            if List.member (ClassCaseName.normalized name) seen then
                ( seen, kept )

            else
                ( ClassCaseName.normalized name :: seen, kept ++ [ implementor ] )
        )
        ( [], [] )
        >> Tuple.second
