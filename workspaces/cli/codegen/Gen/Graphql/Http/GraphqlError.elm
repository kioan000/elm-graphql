module Gen.Graphql.Http.GraphqlError exposing
    ( moduleName_, decoder, annotation_, make_, caseOf_, values_
    )

{-|
# Generated bindings for Graphql.Http.GraphqlError

@docs moduleName_, decoder, annotation_, make_, caseOf_, values_
-}


import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Case


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Http", "GraphqlError" ]


{-| For internal use only.

decoder: Json.Decode.Decoder (List Graphql.Http.GraphqlError.GraphqlError)
-}
decoder : Elm.Expression
decoder =
    Elm.value
        { importFrom = [ "Graphql", "Http", "GraphqlError" ]
        , name = "decoder"
        , annotation =
            Just
                (Type.namedWith
                     [ "Json", "Decode" ]
                     "Decoder"
                     [ Type.list
                         (Type.namedWith
                            [ "Graphql", "Http", "GraphqlError" ]
                            "GraphqlError"
                            []
                         )
                     ]
                )
        }


annotation_ :
    { graphqlError : Type.Annotation
    , location : Type.Annotation
    , possiblyParsedData : Type.Annotation -> Type.Annotation
    }
annotation_ =
    { graphqlError =
        Type.alias
            moduleName_
            "GraphqlError"
            []
            (Type.record
                 [ ( "message", Type.string )
                 , ( "locations"
                   , Type.maybe
                         (Type.list
                              (Type.namedWith
                                   [ "Graphql", "Http", "GraphqlError" ]
                                   "Location"
                                   []
                              )
                         )
                   )
                 , ( "details"
                   , Type.namedWith
                         [ "Dict" ]
                         "Dict"
                         [ Type.string
                         , Type.namedWith [ "Json", "Decode" ] "Value" []
                         ]
                   )
                 ]
            )
    , location =
        Type.alias
            moduleName_
            "Location"
            []
            (Type.record [ ( "line", Type.int ), ( "column", Type.int ) ])
    , possiblyParsedData =
        \possiblyParsedDataArg0 ->
            Type.namedWith
                [ "Graphql", "Http", "GraphqlError" ]
                "PossiblyParsedData"
                [ possiblyParsedDataArg0 ]
    }


make_ :
    { graphqlError :
        { message : Elm.Expression
        , locations : Elm.Expression
        , details : Elm.Expression
        }
        -> Elm.Expression
    , location :
        { line : Elm.Expression, column : Elm.Expression } -> Elm.Expression
    , parsedData : Elm.Expression -> Elm.Expression
    , unparsedData : Elm.Expression -> Elm.Expression
    }
make_ =
    { graphqlError =
        \graphqlError_args ->
            Elm.withType
                (Type.alias
                     [ "Graphql", "Http", "GraphqlError" ]
                     "GraphqlError"
                     []
                     (Type.record
                          [ ( "message", Type.string )
                          , ( "locations"
                            , Type.maybe
                                  (Type.list
                                       (Type.namedWith
                                            [ "Graphql"
                                            , "Http"
                                            , "GraphqlError"
                                            ]
                                            "Location"
                                            []
                                       )
                                  )
                            )
                          , ( "details"
                            , Type.namedWith
                                  [ "Dict" ]
                                  "Dict"
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Json", "Decode" ]
                                      "Value"
                                      []
                                  ]
                            )
                          ]
                     )
                )
                (Elm.record
                     [ Tuple.pair "message" graphqlError_args.message
                     , Tuple.pair "locations" graphqlError_args.locations
                     , Tuple.pair "details" graphqlError_args.details
                     ]
                )
    , location =
        \location_args ->
            Elm.withType
                (Type.alias
                     [ "Graphql", "Http", "GraphqlError" ]
                     "Location"
                     []
                     (Type.record
                          [ ( "line", Type.int ), ( "column", Type.int ) ]
                     )
                )
                (Elm.record
                     [ Tuple.pair "line" location_args.line
                     , Tuple.pair "column" location_args.column
                     ]
                )
    , parsedData =
        \ar0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http", "GraphqlError" ]
                     , name = "ParsedData"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "Http", "GraphqlError" ]
                                  "PossiblyParsedData"
                                  [ Type.var "parsed" ]
                             )
                     }
                )
                [ ar0 ]
    , unparsedData =
        \ar0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http", "GraphqlError" ]
                     , name = "UnparsedData"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "Http", "GraphqlError" ]
                                  "PossiblyParsedData"
                                  [ Type.var "parsed" ]
                             )
                     }
                )
                [ ar0 ]
    }


caseOf_ =
    { possiblyParsedData =
        \possiblyParsedDataExpression possiblyParsedDataTags ->
            Elm.Case.custom
                possiblyParsedDataExpression
                (Type.namedWith
                     [ "Graphql", "Http", "GraphqlError" ]
                     "PossiblyParsedData"
                     [ Type.var "parsed" ]
                )
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "ParsedData"
                       possiblyParsedDataTags.parsedData |> Elm.Arg.item
                                                                  (Elm.Arg.varWith
                                                                         "parsed"
                                                                         (Type.var
                                                                                "parsed"
                                                                         )
                                                                  )
                    )
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType
                       "UnparsedData"
                       possiblyParsedDataTags.unparsedData |> Elm.Arg.item
                                                                    (Elm.Arg.varWith
                                                                           "jsonDecodeValue"
                                                                           (Type.namedWith
                                                                                  [ "Json"
                                                                                  , "Decode"
                                                                                  ]
                                                                                  "Value"
                                                                                  []
                                                                           )
                                                                    )
                    )
                    Basics.identity
                ]
    }


values_ : { decoder : Elm.Expression }
values_ =
    { decoder =
        Elm.value
            { importFrom = [ "Graphql", "Http", "GraphqlError" ]
            , name = "decoder"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Json", "Decode" ]
                         "Decoder"
                         [ Type.list
                             (Type.namedWith
                                [ "Graphql", "Http", "GraphqlError" ]
                                "GraphqlError"
                                []
                             )
                         ]
                    )
            }
    }