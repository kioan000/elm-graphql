module Gen.Graphql.Internal.Builder.Object exposing
    ( moduleName_, scalarDecoder, exhaustiveFragmentSelection, buildFragment, selectionForField, selectionForCompositeField
    , call_, values_
    )

{-|
# Generated bindings for Graphql.Internal.Builder.Object

@docs moduleName_, scalarDecoder, exhaustiveFragmentSelection, buildFragment, selectionForField, selectionForCompositeField
@docs call_, values_
-}


import Elm
import Elm.Annotation as Type


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Internal", "Builder", "Object" ]


{-| Decoder for scalars for use in auto-generated code.

scalarDecoder: Json.Decode.Decoder String
-}
scalarDecoder : Elm.Expression
scalarDecoder =
    Elm.value
        { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
        , name = "scalarDecoder"
        , annotation =
            Just (Type.namedWith [ "Json", "Decode" ] "Decoder" [ Type.string ])
        }


{-| Used to create the `selection` functions in auto-generated code for exhaustive fragments.

exhaustiveFragmentSelection: 
    List (Graphql.SelectionSet.FragmentSelectionSet decodesTo scope)
    -> Graphql.SelectionSet.SelectionSet decodesTo scope
-}
exhaustiveFragmentSelection : List Elm.Expression -> Elm.Expression
exhaustiveFragmentSelection exhaustiveFragmentSelectionArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
             , name = "exhaustiveFragmentSelection"
             , annotation =
                 Just
                     (Type.function
                          [ Type.list
                              (Type.namedWith
                                 [ "Graphql", "SelectionSet" ]
                                 "FragmentSelectionSet"
                                 [ Type.var "decodesTo", Type.var "scope" ]
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesTo", Type.var "scope" ]
                          )
                     )
             }
        )
        [ Elm.list exhaustiveFragmentSelectionArg_ ]


{-| Used to create FragmentSelectionSets for type-specific fragments in auto-generated code.

buildFragment: 
    String
    -> Graphql.SelectionSet.SelectionSet decodesTo selectionLock
    -> Graphql.SelectionSet.FragmentSelectionSet decodesTo fragmentLock
-}
buildFragment : String -> Elm.Expression -> Elm.Expression
buildFragment buildFragmentArg_ buildFragmentArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
             , name = "buildFragment"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo", Type.var "selectionLock" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "FragmentSelectionSet"
                               [ Type.var "decodesTo", Type.var "fragmentLock" ]
                          )
                     )
             }
        )
        [ Elm.string buildFragmentArg_, buildFragmentArg_0 ]


{-| Refer to a field in auto-generated code.

selectionForField: 
    String
    -> String
    -> List Graphql.Internal.Builder.Argument.Argument
    -> Json.Decode.Decoder decodesTo
    -> Graphql.SelectionSet.SelectionSet decodesTo lockedTo
-}
selectionForField :
    String -> String -> List Elm.Expression -> Elm.Expression -> Elm.Expression
selectionForField selectionForFieldArg_ selectionForFieldArg_0 selectionForFieldArg_1 selectionForFieldArg_2 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
             , name = "selectionForField"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.string
                          , Type.list
                              (Type.namedWith
                                 [ "Graphql"
                                 , "Internal"
                                 , "Builder"
                                 , "Argument"
                                 ]
                                 "Argument"
                                 []
                              )
                          , Type.namedWith
                              [ "Json", "Decode" ]
                              "Decoder"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "decodesTo", Type.var "lockedTo" ]
                          )
                     )
             }
        )
        [ Elm.string selectionForFieldArg_
        , Elm.string selectionForFieldArg_0
        , Elm.list selectionForFieldArg_1
        , selectionForFieldArg_2
        ]


{-| Refer to an object in auto-generated code.

selectionForCompositeField: 
    String
    -> List Graphql.Internal.Builder.Argument.Argument
    -> Graphql.SelectionSet.SelectionSet a objectScope
    -> (Json.Decode.Decoder a -> Json.Decode.Decoder b)
    -> Graphql.SelectionSet.SelectionSet b lockedTo
-}
selectionForCompositeField :
    String
    -> List Elm.Expression
    -> Elm.Expression
    -> (Elm.Expression -> Elm.Expression)
    -> Elm.Expression
selectionForCompositeField selectionForCompositeFieldArg_ selectionForCompositeFieldArg_0 selectionForCompositeFieldArg_1 selectionForCompositeFieldArg_2 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
             , name = "selectionForCompositeField"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.list
                              (Type.namedWith
                                 [ "Graphql"
                                 , "Internal"
                                 , "Builder"
                                 , "Argument"
                                 ]
                                 "Argument"
                                 []
                              )
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "a", Type.var "objectScope" ]
                          , Type.function
                              [ Type.namedWith
                                    [ "Json", "Decode" ]
                                    "Decoder"
                                    [ Type.var "a" ]
                              ]
                              (Type.namedWith
                                 [ "Json", "Decode" ]
                                 "Decoder"
                                 [ Type.var "b" ]
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "SelectionSet" ]
                               "SelectionSet"
                               [ Type.var "b", Type.var "lockedTo" ]
                          )
                     )
             }
        )
        [ Elm.string selectionForCompositeFieldArg_
        , Elm.list selectionForCompositeFieldArg_0
        , selectionForCompositeFieldArg_1
        , Elm.functionReduced
            "selectionForCompositeFieldUnpack"
            selectionForCompositeFieldArg_2
        ]


call_ :
    { exhaustiveFragmentSelection : Elm.Expression -> Elm.Expression
    , buildFragment : Elm.Expression -> Elm.Expression -> Elm.Expression
    , selectionForField :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    , selectionForCompositeField :
        Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
        -> Elm.Expression
    }
call_ =
    { exhaustiveFragmentSelection =
        \exhaustiveFragmentSelectionArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom =
                         [ "Graphql", "Internal", "Builder", "Object" ]
                     , name = "exhaustiveFragmentSelection"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.list
                                      (Type.namedWith
                                         [ "Graphql", "SelectionSet" ]
                                         "FragmentSelectionSet"
                                         [ Type.var "decodesTo"
                                         , Type.var "scope"
                                         ]
                                      )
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
                [ exhaustiveFragmentSelectionArg_ ]
    , buildFragment =
        \buildFragmentArg_ buildFragmentArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom =
                         [ "Graphql", "Internal", "Builder", "Object" ]
                     , name = "buildFragment"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.var "selectionLock"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "FragmentSelectionSet"
                                       [ Type.var "decodesTo"
                                       , Type.var "fragmentLock"
                                       ]
                                  )
                             )
                     }
                )
                [ buildFragmentArg_, buildFragmentArg_0 ]
    , selectionForField =
        \selectionForFieldArg_ selectionForFieldArg_0 selectionForFieldArg_1 selectionForFieldArg_2 ->
            Elm.apply
                (Elm.value
                     { importFrom =
                         [ "Graphql", "Internal", "Builder", "Object" ]
                     , name = "selectionForField"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.string
                                  , Type.list
                                      (Type.namedWith
                                         [ "Graphql"
                                         , "Internal"
                                         , "Builder"
                                         , "Argument"
                                         ]
                                         "Argument"
                                         []
                                      )
                                  , Type.namedWith
                                      [ "Json", "Decode" ]
                                      "Decoder"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "decodesTo"
                                       , Type.var "lockedTo"
                                       ]
                                  )
                             )
                     }
                )
                [ selectionForFieldArg_
                , selectionForFieldArg_0
                , selectionForFieldArg_1
                , selectionForFieldArg_2
                ]
    , selectionForCompositeField =
        \selectionForCompositeFieldArg_ selectionForCompositeFieldArg_0 selectionForCompositeFieldArg_1 selectionForCompositeFieldArg_2 ->
            Elm.apply
                (Elm.value
                     { importFrom =
                         [ "Graphql", "Internal", "Builder", "Object" ]
                     , name = "selectionForCompositeField"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.list
                                      (Type.namedWith
                                         [ "Graphql"
                                         , "Internal"
                                         , "Builder"
                                         , "Argument"
                                         ]
                                         "Argument"
                                         []
                                      )
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "a", Type.var "objectScope" ]
                                  , Type.function
                                      [ Type.namedWith
                                            [ "Json", "Decode" ]
                                            "Decoder"
                                            [ Type.var "a" ]
                                      ]
                                      (Type.namedWith
                                         [ "Json", "Decode" ]
                                         "Decoder"
                                         [ Type.var "b" ]
                                      )
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "SelectionSet" ]
                                       "SelectionSet"
                                       [ Type.var "b", Type.var "lockedTo" ]
                                  )
                             )
                     }
                )
                [ selectionForCompositeFieldArg_
                , selectionForCompositeFieldArg_0
                , selectionForCompositeFieldArg_1
                , selectionForCompositeFieldArg_2
                ]
    }


values_ :
    { scalarDecoder : Elm.Expression
    , exhaustiveFragmentSelection : Elm.Expression
    , buildFragment : Elm.Expression
    , selectionForField : Elm.Expression
    , selectionForCompositeField : Elm.Expression
    }
values_ =
    { scalarDecoder =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
            , name = "scalarDecoder"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Json", "Decode" ]
                         "Decoder"
                         [ Type.string ]
                    )
            }
    , exhaustiveFragmentSelection =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
            , name = "exhaustiveFragmentSelection"
            , annotation =
                Just
                    (Type.function
                         [ Type.list
                             (Type.namedWith
                                [ "Graphql", "SelectionSet" ]
                                "FragmentSelectionSet"
                                [ Type.var "decodesTo", Type.var "scope" ]
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo", Type.var "scope" ]
                         )
                    )
            }
    , buildFragment =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
            , name = "buildFragment"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo", Type.var "selectionLock" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "FragmentSelectionSet"
                              [ Type.var "decodesTo", Type.var "fragmentLock" ]
                         )
                    )
            }
    , selectionForField =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
            , name = "selectionForField"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.string
                         , Type.list
                             (Type.namedWith
                                [ "Graphql", "Internal", "Builder", "Argument" ]
                                "Argument"
                                []
                             )
                         , Type.namedWith
                             [ "Json", "Decode" ]
                             "Decoder"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo", Type.var "lockedTo" ]
                         )
                    )
            }
    , selectionForCompositeField =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Builder", "Object" ]
            , name = "selectionForCompositeField"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.list
                             (Type.namedWith
                                [ "Graphql", "Internal", "Builder", "Argument" ]
                                "Argument"
                                []
                             )
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "a", Type.var "objectScope" ]
                         , Type.function
                             [ Type.namedWith
                                   [ "Json", "Decode" ]
                                   "Decoder"
                                   [ Type.var "a" ]
                             ]
                             (Type.namedWith
                                [ "Json", "Decode" ]
                                "Decoder"
                                [ Type.var "b" ]
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "b", Type.var "lockedTo" ]
                         )
                    )
            }
    }