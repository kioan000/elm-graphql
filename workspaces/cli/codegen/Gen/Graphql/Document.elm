module Gen.Graphql.Document exposing
    ( moduleName_, serializeQuery, serializeQueryWithOperationName, serializeMutation, serializeMutationWithOperationName, serializeSubscription
    , serializeQueryForUrl, serializeQueryForUrlWithOperationName, decoder, call_, values_
    )

{-|
# Generated bindings for Graphql.Document

@docs moduleName_, serializeQuery, serializeQueryWithOperationName, serializeMutation, serializeMutationWithOperationName, serializeSubscription
@docs serializeQueryForUrl, serializeQueryForUrlWithOperationName, decoder, call_, values_
-}


import Elm
import Elm.Annotation as Type


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Document" ]


{-| Serialize a query selection set into a string for a GraphQL endpoint.

serializeQuery: 
    Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootQuery
    -> String
-}
serializeQuery : Elm.Expression -> Elm.Expression
serializeQuery serializeQueryArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "serializeQuery"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootQuery"
                                    []
                              ]
                          ]
                          Type.string
                     )
             }
        )
        [ serializeQueryArg_ ]


{-| Serialize a query selection set with an operation name into a string for a GraphQL endpoint.

serializeQueryWithOperationName: 
    String
    -> Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootQuery
    -> String
-}
serializeQueryWithOperationName : String -> Elm.Expression -> Elm.Expression
serializeQueryWithOperationName serializeQueryWithOperationNameArg_ serializeQueryWithOperationNameArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "serializeQueryWithOperationName"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootQuery"
                                    []
                              ]
                          ]
                          Type.string
                     )
             }
        )
        [ Elm.string serializeQueryWithOperationNameArg_
        , serializeQueryWithOperationNameArg_0
        ]


{-| Serialize a mutation selection set into a string for a GraphQL endpoint.

serializeMutation: 
    Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootMutation
    -> String
-}
serializeMutation : Elm.Expression -> Elm.Expression
serializeMutation serializeMutationArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "serializeMutation"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootMutation"
                                    []
                              ]
                          ]
                          Type.string
                     )
             }
        )
        [ serializeMutationArg_ ]


{-| Serialize a mutation selection set with an operation name into a string for a GraphQL endpoint.

serializeMutationWithOperationName: 
    String
    -> Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootMutation
    -> String
-}
serializeMutationWithOperationName : String -> Elm.Expression -> Elm.Expression
serializeMutationWithOperationName serializeMutationWithOperationNameArg_ serializeMutationWithOperationNameArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "serializeMutationWithOperationName"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootMutation"
                                    []
                              ]
                          ]
                          Type.string
                     )
             }
        )
        [ Elm.string serializeMutationWithOperationNameArg_
        , serializeMutationWithOperationNameArg_0
        ]


{-| Serialize a subscription selection set into a string for a GraphQL endpoint.

serializeSubscription: 
    Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootSubscription
    -> String
-}
serializeSubscription : Elm.Expression -> Elm.Expression
serializeSubscription serializeSubscriptionArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "serializeSubscription"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootSubscription"
                                    []
                              ]
                          ]
                          Type.string
                     )
             }
        )
        [ serializeSubscriptionArg_ ]


{-| Serialize a query selection set into a string with minimal whitespace. For
use with a GET request as a query param.

serializeQueryForUrl: 
    Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootQuery
    -> String
-}
serializeQueryForUrl : Elm.Expression -> Elm.Expression
serializeQueryForUrl serializeQueryForUrlArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "serializeQueryForUrl"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootQuery"
                                    []
                              ]
                          ]
                          Type.string
                     )
             }
        )
        [ serializeQueryForUrlArg_ ]


{-| Serialize a query selection set with an operation name into a string with
minimal whitespace. For use with a GET request as a query param.

serializeQueryForUrlWithOperationName: 
    String
    -> Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootQuery
    -> String
-}
serializeQueryForUrlWithOperationName :
    String -> Elm.Expression -> Elm.Expression
serializeQueryForUrlWithOperationName serializeQueryForUrlWithOperationNameArg_ serializeQueryForUrlWithOperationNameArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "serializeQueryForUrlWithOperationName"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootQuery"
                                    []
                              ]
                          ]
                          Type.string
                     )
             }
        )
        [ Elm.string serializeQueryForUrlWithOperationNameArg_
        , serializeQueryForUrlWithOperationNameArg_0
        ]


{-| Decoder a response from the server. This low-level function shouldn't be needed
in the majority of cases. Instead, the high-level functions in `Graphql.Http`
should be used.

decoder: 
    Graphql.SelectionSet.SelectionSet decodesTo scope
    -> Json.Decode.Decoder decodesTo
-}
decoder : Elm.Expression -> Elm.Expression
decoder decoderArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Document" ]
             , name = "decoder"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo", Type.var "scope" ]
                          ]
                          (Type.namedWith
                               [ "Json", "Decode" ]
                               "Decoder"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ decoderArg_ ]


call_ :
    { serializeQuery : Elm.Expression -> Elm.Expression
    , serializeQueryWithOperationName :
        Elm.Expression -> Elm.Expression -> Elm.Expression
    , serializeMutation : Elm.Expression -> Elm.Expression
    , serializeMutationWithOperationName :
        Elm.Expression -> Elm.Expression -> Elm.Expression
    , serializeSubscription : Elm.Expression -> Elm.Expression
    , serializeQueryForUrl : Elm.Expression -> Elm.Expression
    , serializeQueryForUrlWithOperationName :
        Elm.Expression -> Elm.Expression -> Elm.Expression
    , decoder : Elm.Expression -> Elm.Expression
    }
call_ =
    { serializeQuery =
        \serializeQueryArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "serializeQuery"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootQuery"
                                            []
                                      ]
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeQueryArg_ ]
    , serializeQueryWithOperationName =
        \serializeQueryWithOperationNameArg_ serializeQueryWithOperationNameArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "serializeQueryWithOperationName"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootQuery"
                                            []
                                      ]
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeQueryWithOperationNameArg_
                , serializeQueryWithOperationNameArg_0
                ]
    , serializeMutation =
        \serializeMutationArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "serializeMutation"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootMutation"
                                            []
                                      ]
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeMutationArg_ ]
    , serializeMutationWithOperationName =
        \serializeMutationWithOperationNameArg_ serializeMutationWithOperationNameArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "serializeMutationWithOperationName"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootMutation"
                                            []
                                      ]
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeMutationWithOperationNameArg_
                , serializeMutationWithOperationNameArg_0
                ]
    , serializeSubscription =
        \serializeSubscriptionArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "serializeSubscription"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootSubscription"
                                            []
                                      ]
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeSubscriptionArg_ ]
    , serializeQueryForUrl =
        \serializeQueryForUrlArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "serializeQueryForUrl"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootQuery"
                                            []
                                      ]
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeQueryForUrlArg_ ]
    , serializeQueryForUrlWithOperationName =
        \serializeQueryForUrlWithOperationNameArg_ serializeQueryForUrlWithOperationNameArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "serializeQueryForUrlWithOperationName"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootQuery"
                                            []
                                      ]
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeQueryForUrlWithOperationNameArg_
                , serializeQueryForUrlWithOperationNameArg_0
                ]
    , decoder =
        \decoderArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Document" ]
                     , name = "decoder"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo", Type.var "scope" ]
                                  ]
                                  (Type.namedWith
                                       [ "Json", "Decode" ]
                                       "Decoder"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ decoderArg_ ]
    }


values_ :
    { serializeQuery : Elm.Expression
    , serializeQueryWithOperationName : Elm.Expression
    , serializeMutation : Elm.Expression
    , serializeMutationWithOperationName : Elm.Expression
    , serializeSubscription : Elm.Expression
    , serializeQueryForUrl : Elm.Expression
    , serializeQueryForUrlWithOperationName : Elm.Expression
    , decoder : Elm.Expression
    }
values_ =
    { serializeQuery =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "serializeQuery"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootQuery"
                                   []
                             ]
                         ]
                         Type.string
                    )
            }
    , serializeQueryWithOperationName =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "serializeQueryWithOperationName"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootQuery"
                                   []
                             ]
                         ]
                         Type.string
                    )
            }
    , serializeMutation =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "serializeMutation"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootMutation"
                                   []
                             ]
                         ]
                         Type.string
                    )
            }
    , serializeMutationWithOperationName =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "serializeMutationWithOperationName"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootMutation"
                                   []
                             ]
                         ]
                         Type.string
                    )
            }
    , serializeSubscription =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "serializeSubscription"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootSubscription"
                                   []
                             ]
                         ]
                         Type.string
                    )
            }
    , serializeQueryForUrl =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "serializeQueryForUrl"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootQuery"
                                   []
                             ]
                         ]
                         Type.string
                    )
            }
    , serializeQueryForUrlWithOperationName =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "serializeQueryForUrlWithOperationName"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootQuery"
                                   []
                             ]
                         ]
                         Type.string
                    )
            }
    , decoder =
        Elm.value
            { importFrom = [ "Graphql", "Document" ]
            , name = "decoder"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo", Type.var "scope" ]
                         ]
                         (Type.namedWith
                              [ "Json", "Decode" ]
                              "Decoder"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    }