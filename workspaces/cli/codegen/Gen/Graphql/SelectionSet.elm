module Gen.Graphql.SelectionSet exposing
    ( moduleName_, map, map2, map3, map4, map5
    , map6, map7, map8, withDefault, with, hardcoded, succeed
    , empty, mapOrFail, nonNullOrFail, nonNullElementsOrFail, list, dict, foldl
    , annotation_, make_, caseOf_, call_, values_
    )

{-|
# Generated bindings for Graphql.SelectionSet

@docs moduleName_, map, map2, map3, map4, map5
@docs map6, map7, map8, withDefault, with, hardcoded
@docs succeed, empty, mapOrFail, nonNullOrFail, nonNullElementsOrFail, list
@docs dict, foldl, annotation_, make_, caseOf_, call_
@docs values_
-}


import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Case


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "SelectionSet" ]


{-| Maps the data coming back from the GraphQL endpoint. In this example,
`User.name` is a function that the `@dillonkearns/elm-graphql` CLI tool created which tells us
that the `name` field on a `User` object is a String according to your GraphQL
schema.

    import Graphql.Operation exposing (RootQuery)
    import Graphql.SelectionSet exposing (SelectionSet)
    import StarWars.Query as Query

    query : SelectionSet String RootQuery
    query =
        Query.hello |> SelectionSet.map String.toUpper

You can also map to values of a different type. For example, if we
use a (`String -> Int`) map function, it will change the type of our `SelectionSet`
accordingly:

    import Graphql.Operation exposing (RootQuery)
    import Graphql.SelectionSet exposing (SelectionSet)
    import StarWars.Query as Query

    query : SelectionSet Int RootQuery
    query =
        Query.hello |> SelectionSet.map String.length

`SelectionSet.map` is also helpful when using a record to wrap a type:

    import Graphql.Operation exposing (RootQuery)
    import Graphql.SelectionSet exposing (SelectionSet)
    import StarWars.Query as Query

    type alias Response =
        { hello : String }

    query : SelectionSet Response RootQuery
    query =
        SelectionSet.map Response Query.hello

Mapping is also handy when you are dealing with polymorphic GraphQL types
(Interfaces and Unions).

    import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
    import StarWars.Object.Droid as Droid
    import StarWars.Object.Human as Human
    import StarWars.Union
    import StarWars.Union.CharacterUnion

    type HumanOrDroidDetails
        = HumanDetails (Maybe String)
        | DroidDetails (Maybe String)

    heroUnionSelection : SelectionSet HumanOrDroidDetails StarWars.Union.CharacterUnion
    heroUnionSelection =
        StarWars.Union.CharacterUnion.fragments
            { onHuman = SelectionSet.map HumanDetails Human.homePlanet
            , onDroid = SelectionSet.map DroidDetails Droid.primaryFunction
            }

map: 
    (a -> b)
    -> Graphql.SelectionSet.SelectionSet a scope
    -> Graphql.SelectionSet.SelectionSet b scope
-}
map : (Elm.Expression -> Elm.Expression) -> Elm.Expression -> Elm.Expression
map mapArg_ mapArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function [ Type.var "a" ] (Type.var "b")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "a", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "b", Type.var "scope" ]
                          )
                     )
             }
        )
        [ Elm.functionReduced "mapUnpack" mapArg_, mapArg_0 ]


{-| Combine two `SelectionSet`s into one, using the given combine function to
merge the two data sets together.

    import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
    import StarWars.Object
    import StarWars.Object.Human as Human
    import StarWars.Scalar

    type alias Human =
        { name : String
        , id : StarWars.Scalar.Id
        }

    hero : SelectionSet Hero StarWars.Object.Human
    hero =
        SelectionSet.map2 Human
            Human.name
            Human.id

Check out the [`examples`](https://github.com/dillonkearns/elm-graphql/tree/master/examples/src)
folder, there are lots of end-to-end examples there!

map2: 
    (decodesTo1 -> decodesTo2 -> decodesToCombined)
    -> Graphql.SelectionSet.SelectionSet decodesTo1 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo2 scope
    -> Graphql.SelectionSet.SelectionSet decodesToCombined scope
-}
map2 :
    (Elm.Expression -> Elm.Expression -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
map2 map2Arg_ map2Arg_0 map2Arg_1 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map2"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo1", Type.var "decodesTo2" ]
                              (Type.var "decodesToCombined")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo1", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo2", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesToCombined"
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "map2Unpack"
            (\functionReducedUnpack ->
               Elm.functionReduced "unpack" (map2Arg_ functionReducedUnpack)
            )
        , map2Arg_0
        , map2Arg_1
        ]


{-| Combine three `SelectionSet`s into one, using the given combine function to
merge the two data sets together. This gives more clear error messages than the
pipeline syntax (using `SelectionSet.succeed` to start the pipeline
and `SelectionSet.with` to continue it).

    import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
    import StarWars.Interface
    import StarWars.Interface.Character as Character
    import StarWars.Scalar

    type alias Character =
        { name : String
        , id : StarWars.Scalar.Id
        , friends : List String
        }

    characterSelection : SelectionSet Character StarWars.Interface.Character
    characterSelection =
        SelectionSet.map3 Character
            Character.name
            Character.id
            (Character.friends Character.name)

map3: 
    (decodesTo1 -> decodesTo2 -> decodesTo3 -> decodesToCombined)
    -> Graphql.SelectionSet.SelectionSet decodesTo1 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo2 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo3 scope
    -> Graphql.SelectionSet.SelectionSet decodesToCombined scope
-}
map3 :
    (Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
map3 map3Arg_ map3Arg_0 map3Arg_1 map3Arg_2 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map3"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo1"
                              , Type.var "decodesTo2"
                              , Type.var "decodesTo3"
                              ]
                              (Type.var "decodesToCombined")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo1", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo2", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo3", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesToCombined"
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "map3Unpack"
            (\functionReducedUnpack ->
               Elm.functionReduced
                   "unpack"
                   (\functionReducedUnpack0 ->
                        Elm.functionReduced
                            "unpack"
                            ((map3Arg_ functionReducedUnpack)
                                 functionReducedUnpack0
                            )
                   )
            )
        , map3Arg_0
        , map3Arg_1
        , map3Arg_2
        ]


{-| map4: 
    (decodesTo1 -> decodesTo2 -> decodesTo3 -> decodesTo4 -> decodesToCombined)
    -> Graphql.SelectionSet.SelectionSet decodesTo1 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo2 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo3 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo4 scope
    -> Graphql.SelectionSet.SelectionSet decodesToCombined scope
-}
map4 :
    (Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
map4 map4Arg_ map4Arg_0 map4Arg_1 map4Arg_2 map4Arg_3 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map4"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo1"
                              , Type.var "decodesTo2"
                              , Type.var "decodesTo3"
                              , Type.var "decodesTo4"
                              ]
                              (Type.var "decodesToCombined")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo1", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo2", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo3", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo4", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesToCombined"
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "map4Unpack"
            (\functionReducedUnpack ->
               Elm.functionReduced
                   "unpack"
                   (\functionReducedUnpack0 ->
                        Elm.functionReduced
                            "unpack"
                            (\functionReducedUnpack_2_1_2_0_2_0_2_0_0 ->
                                 Elm.functionReduced
                                     "unpack"
                                     (((map4Arg_ functionReducedUnpack)
                                           functionReducedUnpack0
                                      )
                                          functionReducedUnpack_2_1_2_0_2_0_2_0_0
                                     )
                            )
                   )
            )
        , map4Arg_0
        , map4Arg_1
        , map4Arg_2
        , map4Arg_3
        ]


{-| map5: 
    (decodesTo1
    -> decodesTo2
    -> decodesTo3
    -> decodesTo4
    -> decodesTo5
    -> decodesToCombined)
    -> Graphql.SelectionSet.SelectionSet decodesTo1 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo2 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo3 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo4 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo5 scope
    -> Graphql.SelectionSet.SelectionSet decodesToCombined scope
-}
map5 :
    (Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
map5 map5Arg_ map5Arg_0 map5Arg_1 map5Arg_2 map5Arg_3 map5Arg_4 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map5"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo1"
                              , Type.var "decodesTo2"
                              , Type.var "decodesTo3"
                              , Type.var "decodesTo4"
                              , Type.var "decodesTo5"
                              ]
                              (Type.var "decodesToCombined")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo1", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo2", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo3", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo4", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo5", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesToCombined"
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "map5Unpack"
            (\functionReducedUnpack ->
               Elm.functionReduced
                   "unpack"
                   (\functionReducedUnpack0 ->
                        Elm.functionReduced
                            "unpack"
                            (\functionReducedUnpack_2_1_2_0_2_0_2_0_0 ->
                                 Elm.functionReduced
                                     "unpack"
                                     (\functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0 ->
                                          Elm.functionReduced
                                              "unpack"
                                              ((((map5Arg_ functionReducedUnpack
                                                 )
                                                     functionReducedUnpack0
                                                )
                                                    functionReducedUnpack_2_1_2_0_2_0_2_0_0
                                               )
                                                   functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0
                                              )
                                     )
                            )
                   )
            )
        , map5Arg_0
        , map5Arg_1
        , map5Arg_2
        , map5Arg_3
        , map5Arg_4
        ]


{-| map6: 
    (decodesTo1
    -> decodesTo2
    -> decodesTo3
    -> decodesTo4
    -> decodesTo5
    -> decodesTo6
    -> decodesToCombined)
    -> Graphql.SelectionSet.SelectionSet decodesTo1 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo2 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo3 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo4 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo5 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo6 scope
    -> Graphql.SelectionSet.SelectionSet decodesToCombined scope
-}
map6 :
    (Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
map6 map6Arg_ map6Arg_0 map6Arg_1 map6Arg_2 map6Arg_3 map6Arg_4 map6Arg_5 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map6"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo1"
                              , Type.var "decodesTo2"
                              , Type.var "decodesTo3"
                              , Type.var "decodesTo4"
                              , Type.var "decodesTo5"
                              , Type.var "decodesTo6"
                              ]
                              (Type.var "decodesToCombined")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo1", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo2", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo3", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo4", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo5", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo6", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesToCombined"
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "map6Unpack"
            (\functionReducedUnpack ->
               Elm.functionReduced
                   "unpack"
                   (\functionReducedUnpack0 ->
                        Elm.functionReduced
                            "unpack"
                            (\functionReducedUnpack_2_1_2_0_2_0_2_0_0 ->
                                 Elm.functionReduced
                                     "unpack"
                                     (\functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0 ->
                                          Elm.functionReduced
                                              "unpack"
                                              (\functionReducedUnpack_2_1_2_1_2_1_2_0_2_0_2_0_0 ->
                                                   Elm.functionReduced
                                                       "unpack"
                                                       (((((map6Arg_
                                                                functionReducedUnpack
                                                           )
                                                               functionReducedUnpack0
                                                          )
                                                              functionReducedUnpack_2_1_2_0_2_0_2_0_0
                                                         )
                                                             functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0
                                                        )
                                                            functionReducedUnpack_2_1_2_1_2_1_2_0_2_0_2_0_0
                                                       )
                                              )
                                     )
                            )
                   )
            )
        , map6Arg_0
        , map6Arg_1
        , map6Arg_2
        , map6Arg_3
        , map6Arg_4
        , map6Arg_5
        ]


{-| map7: 
    (decodesTo1
    -> decodesTo2
    -> decodesTo3
    -> decodesTo4
    -> decodesTo5
    -> decodesTo6
    -> decodesTo7
    -> decodesToCombined)
    -> Graphql.SelectionSet.SelectionSet decodesTo1 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo2 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo3 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo4 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo5 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo6 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo7 scope
    -> Graphql.SelectionSet.SelectionSet decodesToCombined scope
-}
map7 :
    (Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
map7 map7Arg_ map7Arg_0 map7Arg_1 map7Arg_2 map7Arg_3 map7Arg_4 map7Arg_5 map7Arg_6 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map7"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo1"
                              , Type.var "decodesTo2"
                              , Type.var "decodesTo3"
                              , Type.var "decodesTo4"
                              , Type.var "decodesTo5"
                              , Type.var "decodesTo6"
                              , Type.var "decodesTo7"
                              ]
                              (Type.var "decodesToCombined")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo1", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo2", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo3", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo4", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo5", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo6", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo7", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesToCombined"
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "map7Unpack"
            (\functionReducedUnpack ->
               Elm.functionReduced
                   "unpack"
                   (\functionReducedUnpack0 ->
                        Elm.functionReduced
                            "unpack"
                            (\functionReducedUnpack_2_1_2_0_2_0_2_0_0 ->
                                 Elm.functionReduced
                                     "unpack"
                                     (\functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0 ->
                                          Elm.functionReduced
                                              "unpack"
                                              (\functionReducedUnpack_2_1_2_1_2_1_2_0_2_0_2_0_0 ->
                                                   Elm.functionReduced
                                                       "unpack"
                                                       (\functionReducedUnpack_2_1_2_1_2_1_2_1_2_0_2_0_2_0_0 ->
                                                            Elm.functionReduced
                                                                "unpack"
                                                                ((((((map7Arg_
                                                                          functionReducedUnpack
                                                                     )
                                                                         functionReducedUnpack0
                                                                    )
                                                                        functionReducedUnpack_2_1_2_0_2_0_2_0_0
                                                                   )
                                                                       functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0
                                                                  )
                                                                      functionReducedUnpack_2_1_2_1_2_1_2_0_2_0_2_0_0
                                                                 )
                                                                     functionReducedUnpack_2_1_2_1_2_1_2_1_2_0_2_0_2_0_0
                                                                )
                                                       )
                                              )
                                     )
                            )
                   )
            )
        , map7Arg_0
        , map7Arg_1
        , map7Arg_2
        , map7Arg_3
        , map7Arg_4
        , map7Arg_5
        , map7Arg_6
        ]


{-| map8: 
    (decodesTo1
    -> decodesTo2
    -> decodesTo3
    -> decodesTo4
    -> decodesTo5
    -> decodesTo6
    -> decodesTo7
    -> decodesTo8
    -> decodesToCombined)
    -> Graphql.SelectionSet.SelectionSet decodesTo1 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo2 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo3 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo4 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo5 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo6 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo7 scope
    -> Graphql.SelectionSet.SelectionSet decodesTo8 scope
    -> Graphql.SelectionSet.SelectionSet decodesToCombined scope
-}
map8 :
    (Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
    -> Elm.Expression
map8 map8Arg_ map8Arg_0 map8Arg_1 map8Arg_2 map8Arg_3 map8Arg_4 map8Arg_5 map8Arg_6 map8Arg_7 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "map8"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo1"
                              , Type.var "decodesTo2"
                              , Type.var "decodesTo3"
                              , Type.var "decodesTo4"
                              , Type.var "decodesTo5"
                              , Type.var "decodesTo6"
                              , Type.var "decodesTo7"
                              , Type.var "decodesTo8"
                              ]
                              (Type.var "decodesToCombined")
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo1", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo2", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo3", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo4", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo5", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo6", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo7", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo8", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesToCombined"
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "map8Unpack"
            (\functionReducedUnpack ->
               Elm.functionReduced
                   "unpack"
                   (\functionReducedUnpack0 ->
                        Elm.functionReduced
                            "unpack"
                            (\functionReducedUnpack_2_1_2_0_2_0_2_0_0 ->
                                 Elm.functionReduced
                                     "unpack"
                                     (\functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0 ->
                                          Elm.functionReduced
                                              "unpack"
                                              (\functionReducedUnpack_2_1_2_1_2_1_2_0_2_0_2_0_0 ->
                                                   Elm.functionReduced
                                                       "unpack"
                                                       (\functionReducedUnpack_2_1_2_1_2_1_2_1_2_0_2_0_2_0_0 ->
                                                            Elm.functionReduced
                                                                "unpack"
                                                                (\functionReducedUnpack_2_1_2_1_2_1_2_1_2_1_2_0_2_0_2_0_0 ->
                                                                     Elm.functionReduced
                                                                         "unpack"
                                                                         (((((((map8Arg_
                                                                                    functionReducedUnpack
                                                                               )
                                                                                   functionReducedUnpack0
                                                                              )
                                                                                  functionReducedUnpack_2_1_2_0_2_0_2_0_0
                                                                             )
                                                                                 functionReducedUnpack_2_1_2_1_2_0_2_0_2_0_0
                                                                            )
                                                                                functionReducedUnpack_2_1_2_1_2_1_2_0_2_0_2_0_0
                                                                           )
                                                                               functionReducedUnpack_2_1_2_1_2_1_2_1_2_0_2_0_2_0_0
                                                                          )
                                                                              functionReducedUnpack_2_1_2_1_2_1_2_1_2_1_2_0_2_0_2_0_0
                                                                         )
                                                                )
                                                       )
                                              )
                                     )
                            )
                   )
            )
        , map8Arg_0
        , map8Arg_1
        , map8Arg_2
        , map8Arg_3
        , map8Arg_4
        , map8Arg_5
        , map8Arg_6
        , map8Arg_7
        ]


{-| A helper for mapping a SelectionSet to provide a default value.

withDefault: 
    a
    -> Graphql.SelectionSet.SelectionSet (Maybe a) scope
    -> Graphql.SelectionSet.SelectionSet a scope
-}
withDefault : Elm.Expression -> Elm.Expression -> Elm.Expression
withDefault withDefaultArg_ withDefaultArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "withDefault"
             , annotation =
                 Just
                     (Type.function
                          [ Type.var "a"
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.maybe (Type.var "a"), Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "a", Type.var "scope" ]
                          )
                     )
             }
        )
        [ withDefaultArg_, withDefaultArg_0 ]


{-| See the explanation in the Pipeline section. This function is used
to add `SelectionSet`s onto a pipeline.

with: 
    Graphql.SelectionSet.SelectionSet a scope
    -> Graphql.SelectionSet.SelectionSet (a -> b) scope
    -> Graphql.SelectionSet.SelectionSet b scope
-}
with : Elm.Expression -> Elm.Expression -> Elm.Expression
with withArg_ withArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "with"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "a", Type.var "scope" ]
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.function [ Type.var "a" ] (Type.var "b")
                              , Type.var "scope"
                              ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "b", Type.var "scope" ]
                          )
                     )
             }
        )
        [ withArg_, withArg_0 ]


{-| Include a hardcoded value. This is used analogously to `with` to add values
into a pipeline.

        import StarWars.Enum.Episode as Episode exposing (Episode)
        import StarWars.Object
        import Graphql.SelectionSet as SelectionSet exposing (SelectionSet, with, hardcoded)

        type alias Hero =
            { name : String
            , movie : String
            }

        hero : SelectionSet Hero StarWars.Interface.Character
        hero =
            SelectionSet.succeed Hero
                |> with Character.name
                |> hardcoded "Star Wars"

hardcoded: 
    a
    -> Graphql.SelectionSet.SelectionSet (a -> b) scope
    -> Graphql.SelectionSet.SelectionSet b scope
-}
hardcoded : Elm.Expression -> Elm.Expression -> Elm.Expression
hardcoded hardcodedArg_ hardcodedArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "hardcoded"
             , annotation =
                 Just
                     (Type.function
                          [ Type.var "a"
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.function [ Type.var "a" ] (Type.var "b")
                              , Type.var "scope"
                              ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "b", Type.var "scope" ]
                          )
                     )
             }
        )
        [ hardcodedArg_, hardcodedArg_0 ]


{-| Most commonly `succeed` is used to start a pipeline. See the description
in the Pipeline section above for more.

There are other ways to use `succeed`. It simply takes the value you pass into it
and decodes into that value without looking at the GraphQL response (just like
`Json.Decode.succeed`).

So instead of hardcoding a field like `hardcoded`, `SelectionSet.succeed` hardcodes
an entire `SelectionSet`. This can be useful if you want hardcoded data based on
only the type when using a polymorphic type (Interface or Union).

    import Graphql.SelectionSet as SelectionSet exposing (SelectionSet, with)
    import StarWars.Interface
    import StarWars.Interface.Character as Character

    type alias Character =
        { typename : HumanOrDroid
        , name : String
        }

    type HumanOrDroid
        = Human
        | Droid

    hero : SelectionSet Character StarWars.Interface.Character
    hero =
        SelectionSet.succeed Character
            |> with heroType
            |> with Character.name

    heroType : SelectionSet HumanOrDroid StarWars.Interface.Character
    heroType =
        Character.fragments
            { onHuman = SelectionSet.succeed Human
            , onDroid = SelectionSet.succeed Droid
            }

succeed: a -> Graphql.SelectionSet.SelectionSet a scope
-}
succeed : Elm.Expression -> Elm.Expression
succeed succeedArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "succeed"
             , annotation =
                 Just
                     (Type.function
                          [ Type.var "a" ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "a", Type.var "scope" ]
                          )
                     )
             }
        )
        [ succeedArg_ ]


{-| Useful for Mutations when you don't want any data back.

    import Graphql.Operation exposing (RootMutation)
    import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
    import StarWars.Mutation as Mutation

    sendChatMessage : String -> SelectionSet () RootMutation
    sendChatMessage message =
        Mutation.sendMessage
            { message = message }
            SelectionSet.empty

empty: Graphql.SelectionSet.SelectionSet () scope
-}
empty : Elm.Expression
empty =
    Elm.value
        { importFrom = [ "Graphql", "SelectionSet" ]
        , name = "empty"
        , annotation =
            Just
                (Type.namedWith
                     [ "Graphql", "SelectionSet" ]
                     "SelectionSet"
                     [ Type.unit, Type.var "scope" ]
                )
        }


{-| If the map function provided returns an `Ok` `Result`, it will map to that value.
If it returns an `Err`, the _entire_ response will fail to decode.

    -- NOTE: Iso8601 comes from an external dependency in Elm >= 0.19:
    -- https://package.elm-lang.org/packages/rtfeldman/elm-iso8601-date-strings/latest/


    import Github.Object
    import Github.Object.Repository
    import Github.Scalar
    import Graphql.SelectionSet as SelectionSet exposing (with)
    import Iso8601
    import Time exposing (Posix)

    type alias Timestamps =
        { created : Posix
        , updated : Posix
        }

    timestampsSelection : SelectionSet Timestamps Github.Object.Repository
    timestampsSelection =
        SelectionSet.succeed Timestamps
            |> with (Repository.createdAt |> mapToDateTime)
            |> with (Repository.updatedAt |> mapToDateTime)

    mapToDateTime : Field Github.Scalar.DateTime scope -> Field Posix scope
    mapToDateTime =
        Field.mapOrFail
            (\(Github.Scalar.DateTime value) ->
                Iso8601.toTime value
                    |> Result.mapError
                        (\_ ->
                            "Failed to parse "
                                ++ value
                                ++ " as Iso8601 DateTime."
                        )
            )

mapOrFail: 
    (decodesTo -> Result.Result String mapsTo)
    -> Graphql.SelectionSet.SelectionSet decodesTo scope
    -> Graphql.SelectionSet.SelectionSet mapsTo scope
-}
mapOrFail :
    (Elm.Expression -> Elm.Expression) -> Elm.Expression -> Elm.Expression
mapOrFail mapOrFailArg_ mapOrFailArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "mapOrFail"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "decodesTo" ]
                              (Type.namedWith
                                 [ "Result" ]
                                 "Result"
                                 [ Type.string, Type.var "mapsTo" ]
                              )
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "mapsTo", Type.var "scope" ]
                          )
                     )
             }
        )
        [ Elm.functionReduced "mapOrFailUnpack" mapOrFailArg_, mapOrFailArg_0 ]


{-| Effectively turns an attribute that is `String` => `String!`, or `User` =>
`User!` (if you're not familiar with the GraphQL type language notation, learn more
[here](http://graphql.org/learn/schema/#type-language)).

This will cause your _entire_ decoder to fail if the field comes back as null.
It's far better to fix your schema then to use this escape hatch!

nonNullOrFail: 
    Graphql.SelectionSet.SelectionSet (Maybe decodesTo) scope
    -> Graphql.SelectionSet.SelectionSet decodesTo scope
-}
nonNullOrFail : Elm.Expression -> Elm.Expression
nonNullOrFail nonNullOrFailArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "nonNullOrFail"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.maybe (Type.var "decodesTo")
                              , Type.var "scope"
                              ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesTo", Type.var "scope" ]
                          )
                     )
             }
        )
        [ nonNullOrFailArg_ ]


{-| Effectively turns a field that is `[String]` => `[String!]`, or `[User]` =>
`[User!]` (if you're not familiar with the GraphQL type language notation, learn more
[here](http://graphql.org/learn/schema/#type-language)).

This will cause your _entire_ decoder to fail if any elements in the list for this
field comes back as null.
It's far better to fix your schema then to use this escape hatch!

Often GraphQL schemas will contain things like `[String]` (i.e. a nullable list
of nullable strings) when they really mean `[String!]!` (a non-nullable list of
non-nullable strings). You can chain together these nullable helpers if for some
reason you can't go in and fix this in the schema, for example:

    releases : SelectionSet (List Release) Github.Object.ReleaseConnection
    releases =
        Github.Object.ReleaseConnection.nodes release
            |> Field.nonNullOrFail
            |> Field.nonNullElementsOrFail

Without the `Field.nonNull...` transformations here, the type would be
`SelectionSet (Maybe (List (Maybe Release))) Github.Object.ReleaseConnection`.

nonNullElementsOrFail: 
    Graphql.SelectionSet.SelectionSet (List (Maybe decodesTo)) scope
    -> Graphql.SelectionSet.SelectionSet (List decodesTo) scope
-}
nonNullElementsOrFail : Elm.Expression -> Elm.Expression
nonNullElementsOrFail nonNullElementsOrFailArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "nonNullElementsOrFail"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.list (Type.maybe (Type.var "decodesTo"))
                              , Type.var "scope"
                              ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.list (Type.var "decodesTo")
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ nonNullElementsOrFailArg_ ]


{-| Combine a `List` of `SelectionSet`s into a single `SelectionSet`.
Note that the `SelectionSet`s must first be coerced into the same type if they
are not already. Usually you'll just want to use `map2` and other functions in
that section of these docs.

    import Graphql.Operation exposing (RootQuery)
    import Graphql.OptionalArgument exposing (OptionalArgument(..))
    import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
    import Swapi.Enum.Episode as Episode exposing (Episode)
    import Swapi.Interface.Character as Character
    import Swapi.Query as Query

    heros : SelectionSet (List String) RootQuery
    heros =
        Episode.list
            |> List.map
                (\episode ->
                    Query.hero
                        (\optionals -> { optionals | episode = Present episode })
                        Character.name
                )
            |> SelectionSet.list

list: 
    List (Graphql.SelectionSet.SelectionSet a scope)
    -> Graphql.SelectionSet.SelectionSet (List a) scope
-}
list : List Elm.Expression -> Elm.Expression
list listArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "list"
             , annotation =
                 Just
                     (Type.function
                          [ Type.list
                              (Type.namedWith
                                 [ "Graphql", "SelectionSet" ]
                                 "SelectionSet"
                                 [ Type.var "a", Type.var "scope" ]
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.list (Type.var "a"), Type.var "scope" ]
                          )
                     )
             }
        )
        [ Elm.list listArg_ ]


{-| Combine several `SelectionSet`s into a single `SelectionSet`. The
`String`s are used as the `Dict` keys and the result of the `SelectionSet`s
will be the values in the `Dict`. Note that the `SelectionSet`s must first
be coerced into the same type if they are not already. Usually you'll just
want to use `map2` and other functions in that section of these docs.

    import Graphql.Operation exposing (RootQuery)
    import Graphql.OptionalArgument exposing (OptionalArgument(..))
    import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
    import Swapi.Enum.Episode as Episode exposing (Episode)
    import Swapi.Interface.Character as Character
    import Swapi.Query as Query

    herosDict : SelectionSet (Dict String String) RootQuery
    herosDict =
        Episode.list
            |> List.map
                (\episode ->
                    ( Episode.toString episode
                    , Query.hero
                        (\optionals -> { optionals | episode = Present episode })
                        Character.name
                    )
                )
            |> SelectionSet.dict

dict: 
    List ( String, Graphql.SelectionSet.SelectionSet a scope )
    -> Graphql.SelectionSet.SelectionSet (Dict.Dict String a) scope
-}
dict : List Elm.Expression -> Elm.Expression
dict dictArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "dict"
             , annotation =
                 Just
                     (Type.function
                          [ Type.list
                              (Type.tuple
                                 Type.string
                                 (Type.namedWith
                                    [ "Graphql", "SelectionSet" ]
                                    "SelectionSet"
                                    [ Type.var "a", Type.var "scope" ]
                                 )
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.namedWith
                                   [ "Dict" ]
                                   "Dict"
                                   [ Type.string, Type.var "a" ]
                               , Type.var "scope"
                               ]
                          )
                     )
             }
        )
        [ Elm.list dictArg_ ]


{-| Fold over each of the values in a list of `SelectionSet`s.

    query : SelectionSet Response RootQuery
    query =
        SelectionSet.foldl (+)
            0
            ([ { owner = "dillonkearns", name = "mobster" }
             , { owner = "dillonkearns", name = "elm-graphql" }
             , { owner = "dillonkearns", name = "elm-typescript-interop" }
             ]
                |> List.map (\args -> Query.repository args stargazerCount)
                |> List.map SelectionSet.nonNullOrFail
            )

    stargazerCount : SelectionSet Int Github.Object.Repository
    stargazerCount =
        Repository.stargazers identity Github.Object.StargazerConnection.totalCount

foldl: 
    (item -> combined -> combined)
    -> combined
    -> List (Graphql.SelectionSet.SelectionSet item scope)
    -> Graphql.SelectionSet.SelectionSet combined scope
-}
foldl :
    (Elm.Expression -> Elm.Expression -> Elm.Expression)
    -> Elm.Expression
    -> List Elm.Expression
    -> Elm.Expression
foldl foldlArg_ foldlArg_0 foldlArg_1 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "SelectionSet" ]
             , name = "foldl"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "item", Type.var "combined" ]
                              (Type.var "combined")
                          , Type.var "combined"
                          , Type.list
                              (Type.namedWith
                                 [ "Graphql", "SelectionSet" ]
                                 "SelectionSet"
                                 [ Type.var "item", Type.var "scope" ]
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "combined", Type.var "scope" ]
                          )
                     )
             }
        )
        [ Elm.functionReduced
            "foldlUnpack"
            (\functionReducedUnpack ->
               Elm.functionReduced "unpack" (foldlArg_ functionReducedUnpack)
            )
        , foldlArg_0
        , Elm.list foldlArg_1
        ]


annotation_ :
    { selectionSet : Type.Annotation -> Type.Annotation -> Type.Annotation
    , fragmentSelectionSet :
        Type.Annotation -> Type.Annotation -> Type.Annotation
    }
annotation_ =
    { selectionSet =
        \selectionSetArg0 selectionSetArg1 ->
            Type.namedWith
                [ "Graphql", "SelectionSet" ]
                "SelectionSet"
                [ selectionSetArg0, selectionSetArg1 ]
    , fragmentSelectionSet =
        \fragmentSelectionSetArg0 fragmentSelectionSetArg1 ->
            Type.namedWith
                [ "Graphql", "SelectionSet" ]
                "FragmentSelectionSet"
                [ fragmentSelectionSetArg0, fragmentSelectionSetArg1 ]
    }


make_ :
    { selectionSet : Elm.Expression -> Elm.Expression -> Elm.Expression
    , fragmentSelectionSet :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    }
make_ =
    { selectionSet =
        \ar0 ar1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "SelectionSet"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "SelectionSet" ]
                                  "SelectionSet"
                                  [ Type.var "decodesTo", Type.var "scope" ]
                             )
                     }
                )
                [ ar0, ar1 ]
    , fragmentSelectionSet =
        \ar0 ar1 ar2 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "FragmentSelectionSet"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "SelectionSet" ]
                                  "FragmentSelectionSet"
                                  [ Type.var "decodesTo", Type.var "scope" ]
                             )
                     }
                )
                [ ar0, ar1, ar2 ]
    }


caseOf_ =
    { selectionSet =
        \selectionSetExpression selectionSetTags ->
            Elm.Case.custom
                selectionSetExpression
                (Type.namedWith
                     [ "Graphql", "SelectionSet" ]
                     "SelectionSet"
                     [ Type.var "decodesTo", Type.var "scope" ]
                )
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "SelectionSet"
                       selectionSetTags.selectionSet |> Elm.Arg.item
                                                              (Elm.Arg.varWith
                                                                     "arg_0"
                                                                     (Type.list
                                                                            (Type.namedWith
                                                                                   [ "Graphql"
                                                                                   , "RawField"
                                                                                   ]
                                                                                   "RawField"
                                                                                   []
                                                                            )
                                                                     )
                                                              ) |> Elm.Arg.item
                                                                         (Elm.Arg.varWith
                                                                                "jsonDecodeDecoder"
                                                                                (Type.namedWith
                                                                                       [ "Json"
                                                                                       , "Decode"
                                                                                       ]
                                                                                       "Decoder"
                                                                                       [ Type.var
                                                                                             "decodesTo"
                                                                                       ]
                                                                                )
                                                                         )
                    )
                    Basics.identity
                ]
    , fragmentSelectionSet =
        \fragmentSelectionSetExpression fragmentSelectionSetTags ->
            Elm.Case.custom
                fragmentSelectionSetExpression
                (Type.namedWith
                     [ "Graphql", "SelectionSet" ]
                     "FragmentSelectionSet"
                     [ Type.var "decodesTo", Type.var "scope" ]
                )
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "FragmentSelectionSet"
                       fragmentSelectionSetTags.fragmentSelectionSet |> Elm.Arg.item
                                                                              (Elm.Arg.varWith
                                                                                     "arg_0"
                                                                                     Type.string
                                                                              ) |> Elm.Arg.item
                                                                                         (Elm.Arg.varWith
                                                                                                "arg_1"
                                                                                                (Type.list
                                                                                                       (Type.namedWith
                                                                                                              [ "Graphql"
                                                                                                              , "RawField"
                                                                                                              ]
                                                                                                              "RawField"
                                                                                                              []
                                                                                                       )
                                                                                                )
                                                                                         ) |> Elm.Arg.item
                                                                                                    (Elm.Arg.varWith
                                                                                                           "jsonDecodeDecoder"
                                                                                                           (Type.namedWith
                                                                                                                  [ "Json"
                                                                                                                  , "Decode"
                                                                                                                  ]
                                                                                                                  "Decoder"
                                                                                                                  [ Type.var
                                                                                                                        "decodesTo"
                                                                                                                  ]
                                                                                                           )
                                                                                                    )
                    )
                    Basics.identity
                ]
    }


call_ :
    { map : Elm.Expression -> Elm.Expression -> Elm.Expression
    , map2 :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    , map3 :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    , map4 :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    , map5 :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    , map6 :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    , map7 :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    , map8 :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    , withDefault : Elm.Expression -> Elm.Expression -> Elm.Expression
    , with : Elm.Expression -> Elm.Expression -> Elm.Expression
    , hardcoded : Elm.Expression -> Elm.Expression -> Elm.Expression
    , succeed : Elm.Expression -> Elm.Expression
    , mapOrFail : Elm.Expression -> Elm.Expression -> Elm.Expression
    , nonNullOrFail : Elm.Expression -> Elm.Expression
    , nonNullElementsOrFail : Elm.Expression -> Elm.Expression
    , list : Elm.Expression -> Elm.Expression
    , dict : Elm.Expression -> Elm.Expression
    , foldl :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    }
call_ =
    { map =
        \mapArg_ mapArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "a" ]
                                      (Type.var "b")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "a", Type.var "scope" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "b", Type.var "scope" ]
                                  )
                             )
                     }
                )
                [ mapArg_, mapArg_0 ]
    , map2 =
        \map2Arg_ map2Arg_0 map2Arg_1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map2"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo1"
                                      , Type.var "decodesTo2"
                                      ]
                                      (Type.var "decodesToCombined")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo1"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo2"
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesToCombined"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ map2Arg_, map2Arg_0, map2Arg_1 ]
    , map3 =
        \map3Arg_ map3Arg_0 map3Arg_1 map3Arg_2 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map3"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo1"
                                      , Type.var "decodesTo2"
                                      , Type.var "decodesTo3"
                                      ]
                                      (Type.var "decodesToCombined")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo1"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo2"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo3"
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesToCombined"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ map3Arg_, map3Arg_0, map3Arg_1, map3Arg_2 ]
    , map4 =
        \map4Arg_ map4Arg_0 map4Arg_1 map4Arg_2 map4Arg_3 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map4"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo1"
                                      , Type.var "decodesTo2"
                                      , Type.var "decodesTo3"
                                      , Type.var "decodesTo4"
                                      ]
                                      (Type.var "decodesToCombined")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo1"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo2"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo3"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo4"
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesToCombined"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ map4Arg_, map4Arg_0, map4Arg_1, map4Arg_2, map4Arg_3 ]
    , map5 =
        \map5Arg_ map5Arg_0 map5Arg_1 map5Arg_2 map5Arg_3 map5Arg_4 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map5"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo1"
                                      , Type.var "decodesTo2"
                                      , Type.var "decodesTo3"
                                      , Type.var "decodesTo4"
                                      , Type.var "decodesTo5"
                                      ]
                                      (Type.var "decodesToCombined")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo1"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo2"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo3"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo4"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo5"
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesToCombined"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ map5Arg_
                , map5Arg_0
                , map5Arg_1
                , map5Arg_2
                , map5Arg_3
                , map5Arg_4
                ]
    , map6 =
        \map6Arg_ map6Arg_0 map6Arg_1 map6Arg_2 map6Arg_3 map6Arg_4 map6Arg_5 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map6"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo1"
                                      , Type.var "decodesTo2"
                                      , Type.var "decodesTo3"
                                      , Type.var "decodesTo4"
                                      , Type.var "decodesTo5"
                                      , Type.var "decodesTo6"
                                      ]
                                      (Type.var "decodesToCombined")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo1"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo2"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo3"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo4"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo5"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo6"
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesToCombined"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ map6Arg_
                , map6Arg_0
                , map6Arg_1
                , map6Arg_2
                , map6Arg_3
                , map6Arg_4
                , map6Arg_5
                ]
    , map7 =
        \map7Arg_ map7Arg_0 map7Arg_1 map7Arg_2 map7Arg_3 map7Arg_4 map7Arg_5 map7Arg_6 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map7"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo1"
                                      , Type.var "decodesTo2"
                                      , Type.var "decodesTo3"
                                      , Type.var "decodesTo4"
                                      , Type.var "decodesTo5"
                                      , Type.var "decodesTo6"
                                      , Type.var "decodesTo7"
                                      ]
                                      (Type.var "decodesToCombined")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo1"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo2"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo3"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo4"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo5"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo6"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo7"
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesToCombined"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ map7Arg_
                , map7Arg_0
                , map7Arg_1
                , map7Arg_2
                , map7Arg_3
                , map7Arg_4
                , map7Arg_5
                , map7Arg_6
                ]
    , map8 =
        \map8Arg_ map8Arg_0 map8Arg_1 map8Arg_2 map8Arg_3 map8Arg_4 map8Arg_5 map8Arg_6 map8Arg_7 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "map8"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo1"
                                      , Type.var "decodesTo2"
                                      , Type.var "decodesTo3"
                                      , Type.var "decodesTo4"
                                      , Type.var "decodesTo5"
                                      , Type.var "decodesTo6"
                                      , Type.var "decodesTo7"
                                      , Type.var "decodesTo8"
                                      ]
                                      (Type.var "decodesToCombined")
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo1"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo2"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo3"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo4"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo5"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo6"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo7"
                                      , Type.var "scope"
                                      ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo8"
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesToCombined"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ map8Arg_
                , map8Arg_0
                , map8Arg_1
                , map8Arg_2
                , map8Arg_3
                , map8Arg_4
                , map8Arg_5
                , map8Arg_6
                , map8Arg_7
                ]
    , withDefault =
        \withDefaultArg_ withDefaultArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "withDefault"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.var "a"
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.maybe (Type.var "a")
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "a", Type.var "scope" ]
                                  )
                             )
                     }
                )
                [ withDefaultArg_, withDefaultArg_0 ]
    , with =
        \withArg_ withArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "with"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "a", Type.var "scope" ]
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.function
                                            [ Type.var "a" ]
                                            (Type.var "b")
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "b", Type.var "scope" ]
                                  )
                             )
                     }
                )
                [ withArg_, withArg_0 ]
    , hardcoded =
        \hardcodedArg_ hardcodedArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "hardcoded"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.var "a"
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.function
                                            [ Type.var "a" ]
                                            (Type.var "b")
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "b", Type.var "scope" ]
                                  )
                             )
                     }
                )
                [ hardcodedArg_, hardcodedArg_0 ]
    , succeed =
        \succeedArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "succeed"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.var "a" ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "a", Type.var "scope" ]
                                  )
                             )
                     }
                )
                [ succeedArg_ ]
    , mapOrFail =
        \mapOrFailArg_ mapOrFailArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "mapOrFail"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "decodesTo" ]
                                      (Type.namedWith
                                         [ "Result" ]
                                         "Result"
                                         [ Type.string, Type.var "mapsTo" ]
                                      )
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo", Type.var "scope" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "mapsTo", Type.var "scope" ]
                                  )
                             )
                     }
                )
                [ mapOrFailArg_, mapOrFailArg_0 ]
    , nonNullOrFail =
        \nonNullOrFailArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "nonNullOrFail"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.maybe (Type.var "decodesTo")
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesTo"
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ nonNullOrFailArg_ ]
    , nonNullElementsOrFail =
        \nonNullElementsOrFailArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "nonNullElementsOrFail"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.list
                                            (Type.maybe (Type.var "decodesTo"))
                                      , Type.var "scope"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.list (Type.var "decodesTo")
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ nonNullElementsOrFailArg_ ]
    , list =
        \listArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "list"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.list
                                      (Type.namedWith
                                         [ "Graphql", "SelectionSet" ]
                                         "SelectionSet"
                                         [ Type.var "a", Type.var "scope" ]
                                      )
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.list (Type.var "a")
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ listArg_ ]
    , dict =
        \dictArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "dict"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.list
                                      (Type.tuple
                                         Type.string
                                         (Type.namedWith
                                            [ "Graphql", "SelectionSet" ]
                                            "SelectionSet"
                                            [ Type.var "a", Type.var "scope" ]
                                         )
                                      )
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.namedWith
                                           [ "Dict" ]
                                           "Dict"
                                           [ Type.string, Type.var "a" ]
                                       , Type.var "scope"
                                       ]
                                  )
                             )
                     }
                )
                [ dictArg_ ]
    , foldl =
        \foldlArg_ foldlArg_0 foldlArg_1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "SelectionSet" ]
                     , name = "foldl"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "item", Type.var "combined" ]
                                      (Type.var "combined")
                                  , Type.var "combined"
                                  , Type.list
                                      (Type.namedWith
                                         [ "Graphql", "SelectionSet" ]
                                         "SelectionSet"
                                         [ Type.var "item", Type.var "scope" ]
                                      )
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "combined", Type.var "scope" ]
                                  )
                             )
                     }
                )
                [ foldlArg_, foldlArg_0, foldlArg_1 ]
    }


values_ :
    { map : Elm.Expression
    , map2 : Elm.Expression
    , map3 : Elm.Expression
    , map4 : Elm.Expression
    , map5 : Elm.Expression
    , map6 : Elm.Expression
    , map7 : Elm.Expression
    , map8 : Elm.Expression
    , withDefault : Elm.Expression
    , with : Elm.Expression
    , hardcoded : Elm.Expression
    , succeed : Elm.Expression
    , empty : Elm.Expression
    , mapOrFail : Elm.Expression
    , nonNullOrFail : Elm.Expression
    , nonNullElementsOrFail : Elm.Expression
    , list : Elm.Expression
    , dict : Elm.Expression
    , foldl : Elm.Expression
    }
values_ =
    { map =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map"
            , annotation =
                Just
                    (Type.function
                         [ Type.function [ Type.var "a" ] (Type.var "b")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "a", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "b", Type.var "scope" ]
                         )
                    )
            }
    , map2 =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map2"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo1", Type.var "decodesTo2" ]
                             (Type.var "decodesToCombined")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo1", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo2", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesToCombined", Type.var "scope" ]
                         )
                    )
            }
    , map3 =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map3"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo1"
                             , Type.var "decodesTo2"
                             , Type.var "decodesTo3"
                             ]
                             (Type.var "decodesToCombined")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo1", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo2", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo3", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesToCombined", Type.var "scope" ]
                         )
                    )
            }
    , map4 =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map4"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo1"
                             , Type.var "decodesTo2"
                             , Type.var "decodesTo3"
                             , Type.var "decodesTo4"
                             ]
                             (Type.var "decodesToCombined")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo1", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo2", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo3", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo4", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesToCombined", Type.var "scope" ]
                         )
                    )
            }
    , map5 =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map5"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo1"
                             , Type.var "decodesTo2"
                             , Type.var "decodesTo3"
                             , Type.var "decodesTo4"
                             , Type.var "decodesTo5"
                             ]
                             (Type.var "decodesToCombined")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo1", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo2", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo3", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo4", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo5", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesToCombined", Type.var "scope" ]
                         )
                    )
            }
    , map6 =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map6"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo1"
                             , Type.var "decodesTo2"
                             , Type.var "decodesTo3"
                             , Type.var "decodesTo4"
                             , Type.var "decodesTo5"
                             , Type.var "decodesTo6"
                             ]
                             (Type.var "decodesToCombined")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo1", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo2", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo3", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo4", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo5", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo6", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesToCombined", Type.var "scope" ]
                         )
                    )
            }
    , map7 =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map7"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo1"
                             , Type.var "decodesTo2"
                             , Type.var "decodesTo3"
                             , Type.var "decodesTo4"
                             , Type.var "decodesTo5"
                             , Type.var "decodesTo6"
                             , Type.var "decodesTo7"
                             ]
                             (Type.var "decodesToCombined")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo1", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo2", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo3", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo4", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo5", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo6", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo7", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesToCombined", Type.var "scope" ]
                         )
                    )
            }
    , map8 =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "map8"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo1"
                             , Type.var "decodesTo2"
                             , Type.var "decodesTo3"
                             , Type.var "decodesTo4"
                             , Type.var "decodesTo5"
                             , Type.var "decodesTo6"
                             , Type.var "decodesTo7"
                             , Type.var "decodesTo8"
                             ]
                             (Type.var "decodesToCombined")
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo1", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo2", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo3", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo4", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo5", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo6", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo7", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo8", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesToCombined", Type.var "scope" ]
                         )
                    )
            }
    , withDefault =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "withDefault"
            , annotation =
                Just
                    (Type.function
                         [ Type.var "a"
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.maybe (Type.var "a"), Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "a", Type.var "scope" ]
                         )
                    )
            }
    , with =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "with"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "a", Type.var "scope" ]
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.function [ Type.var "a" ] (Type.var "b")
                             , Type.var "scope"
                             ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "b", Type.var "scope" ]
                         )
                    )
            }
    , hardcoded =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "hardcoded"
            , annotation =
                Just
                    (Type.function
                         [ Type.var "a"
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.function [ Type.var "a" ] (Type.var "b")
                             , Type.var "scope"
                             ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "b", Type.var "scope" ]
                         )
                    )
            }
    , succeed =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "succeed"
            , annotation =
                Just
                    (Type.function
                         [ Type.var "a" ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "a", Type.var "scope" ]
                         )
                    )
            }
    , empty =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "empty"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Graphql", "SelectionSet" ]
                         "SelectionSet"
                         [ Type.unit, Type.var "scope" ]
                    )
            }
    , mapOrFail =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "mapOrFail"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "decodesTo" ]
                             (Type.namedWith
                                [ "Result" ]
                                "Result"
                                [ Type.string, Type.var "mapsTo" ]
                             )
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "mapsTo", Type.var "scope" ]
                         )
                    )
            }
    , nonNullOrFail =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "nonNullOrFail"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.maybe (Type.var "decodesTo")
                             , Type.var "scope"
                             ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo", Type.var "scope" ]
                         )
                    )
            }
    , nonNullElementsOrFail =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "nonNullElementsOrFail"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.list (Type.maybe (Type.var "decodesTo"))
                             , Type.var "scope"
                             ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.list (Type.var "decodesTo")
                              , Type.var "scope"
                              ]
                         )
                    )
            }
    , list =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "list"
            , annotation =
                Just
                    (Type.function
                         [ Type.list
                             (Type.namedWith
                                [ "Graphql", "SelectionSet" ]
                                "SelectionSet"
                                [ Type.var "a", Type.var "scope" ]
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.list (Type.var "a"), Type.var "scope" ]
                         )
                    )
            }
    , dict =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "dict"
            , annotation =
                Just
                    (Type.function
                         [ Type.list
                             (Type.tuple
                                Type.string
                                (Type.namedWith
                                   [ "Graphql", "SelectionSet" ]
                                   "SelectionSet"
                                   [ Type.var "a", Type.var "scope" ]
                                )
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.namedWith
                                  [ "Dict" ]
                                  "Dict"
                                  [ Type.string, Type.var "a" ]
                              , Type.var "scope"
                              ]
                         )
                    )
            }
    , foldl =
        Elm.value
            { importFrom = [ "Graphql", "SelectionSet" ]
            , name = "foldl"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "item", Type.var "combined" ]
                             (Type.var "combined")
                         , Type.var "combined"
                         , Type.list
                             (Type.namedWith
                                [ "Graphql", "SelectionSet" ]
                                "SelectionSet"
                                [ Type.var "item", Type.var "scope" ]
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "combined", Type.var "scope" ]
                         )
                    )
            }
    }