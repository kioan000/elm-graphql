module Gen.Graphql.Internal.Builder.Argument exposing
    ( moduleName_, optional, required, annotation_, make_, caseOf_
    , call_, values_
    )

{-|
# Generated bindings for Graphql.Internal.Builder.Argument

@docs moduleName_, optional, required, annotation_, make_, caseOf_
@docs call_, values_
-}


import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Case


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Internal", "Builder", "Argument" ]


{-| Used for passing optional arguments in generated code.

optional: 
    String
    -> Graphql.OptionalArgument.OptionalArgument a
    -> (a -> Graphql.Internal.Encode.Value)
    -> Maybe Graphql.Internal.Builder.Argument.Argument
-}
optional :
    String
    -> Elm.Expression
    -> (Elm.Expression -> Elm.Expression)
    -> Elm.Expression
optional optionalArg_ optionalArg_0 optionalArg_1 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Builder", "Argument" ]
             , name = "optional"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "OptionalArgument" ]
                              "OptionalArgument"
                              [ Type.var "a" ]
                          , Type.function
                              [ Type.var "a" ]
                              (Type.namedWith
                                 [ "Graphql", "Internal", "Encode" ]
                                 "Value"
                                 []
                              )
                          ]
                          (Type.maybe
                               (Type.namedWith
                                    [ "Graphql"
                                    , "Internal"
                                    , "Builder"
                                    , "Argument"
                                    ]
                                    "Argument"
                                    []
                               )
                          )
                     )
             }
        )
        [ Elm.string optionalArg_
        , optionalArg_0
        , Elm.functionReduced "optionalUnpack" optionalArg_1
        ]


{-| Used for passing required arguments in generated code.

required: 
    String
    -> a
    -> (a -> Graphql.Internal.Encode.Value)
    -> Graphql.Internal.Builder.Argument.Argument
-}
required :
    String
    -> Elm.Expression
    -> (Elm.Expression -> Elm.Expression)
    -> Elm.Expression
required requiredArg_ requiredArg_0 requiredArg_1 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Builder", "Argument" ]
             , name = "required"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.var "a"
                          , Type.function
                              [ Type.var "a" ]
                              (Type.namedWith
                                 [ "Graphql", "Internal", "Encode" ]
                                 "Value"
                                 []
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Builder", "Argument" ]
                               "Argument"
                               []
                          )
                     )
             }
        )
        [ Elm.string requiredArg_
        , requiredArg_0
        , Elm.functionReduced "requiredUnpack" requiredArg_1
        ]


annotation_ : { argument : Type.Annotation }
annotation_ =
    { argument =
        Type.namedWith
            [ "Graphql", "Internal", "Builder", "Argument" ]
            "Argument"
            []
    }


make_ : { argument : Elm.Expression -> Elm.Expression -> Elm.Expression }
make_ =
    { argument =
        \ar0 ar1 ->
            Elm.apply
                (Elm.value
                     { importFrom =
                         [ "Graphql", "Internal", "Builder", "Argument" ]
                     , name = "Argument"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql"
                                  , "Internal"
                                  , "Builder"
                                  , "Argument"
                                  ]
                                  "Argument"
                                  []
                             )
                     }
                )
                [ ar0, ar1 ]
    }


caseOf_ =
    { argument =
        \argumentExpression argumentTags ->
            Elm.Case.custom
                argumentExpression
                (Type.namedWith
                     [ "Graphql", "Internal", "Builder", "Argument" ]
                     "Argument"
                     []
                )
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "Argument"
                       argumentTags.argument |> Elm.Arg.item
                                                      (Elm.Arg.varWith
                                                             "arg_0"
                                                             Type.string
                                                      ) |> Elm.Arg.item
                                                                 (Elm.Arg.varWith
                                                                        "graphqlInternalEncodeValue"
                                                                        (Type.namedWith
                                                                               [ "Graphql"
                                                                               , "Internal"
                                                                               , "Encode"
                                                                               ]
                                                                               "Value"
                                                                               []
                                                                        )
                                                                 )
                    )
                    Basics.identity
                ]
    }


call_ :
    { optional :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    , required :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    }
call_ =
    { optional =
        \optionalArg_ optionalArg_0 optionalArg_1 ->
            Elm.apply
                (Elm.value
                     { importFrom =
                         [ "Graphql", "Internal", "Builder", "Argument" ]
                     , name = "optional"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "OptionalArgument" ]
                                      "OptionalArgument"
                                      [ Type.var "a" ]
                                  , Type.function
                                      [ Type.var "a" ]
                                      (Type.namedWith
                                         [ "Graphql", "Internal", "Encode" ]
                                         "Value"
                                         []
                                      )
                                  ]
                                  (Type.maybe
                                       (Type.namedWith
                                            [ "Graphql"
                                            , "Internal"
                                            , "Builder"
                                            , "Argument"
                                            ]
                                            "Argument"
                                            []
                                       )
                                  )
                             )
                     }
                )
                [ optionalArg_, optionalArg_0, optionalArg_1 ]
    , required =
        \requiredArg_ requiredArg_0 requiredArg_1 ->
            Elm.apply
                (Elm.value
                     { importFrom =
                         [ "Graphql", "Internal", "Builder", "Argument" ]
                     , name = "required"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.var "a"
                                  , Type.function
                                      [ Type.var "a" ]
                                      (Type.namedWith
                                         [ "Graphql", "Internal", "Encode" ]
                                         "Value"
                                         []
                                      )
                                  ]
                                  (Type.namedWith
                                       [ "Graphql"
                                       , "Internal"
                                       , "Builder"
                                       , "Argument"
                                       ]
                                       "Argument"
                                       []
                                  )
                             )
                     }
                )
                [ requiredArg_, requiredArg_0, requiredArg_1 ]
    }


values_ : { optional : Elm.Expression, required : Elm.Expression }
values_ =
    { optional =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Builder", "Argument" ]
            , name = "optional"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "OptionalArgument" ]
                             "OptionalArgument"
                             [ Type.var "a" ]
                         , Type.function
                             [ Type.var "a" ]
                             (Type.namedWith
                                [ "Graphql", "Internal", "Encode" ]
                                "Value"
                                []
                             )
                         ]
                         (Type.maybe
                              (Type.namedWith
                                   [ "Graphql"
                                   , "Internal"
                                   , "Builder"
                                   , "Argument"
                                   ]
                                   "Argument"
                                   []
                              )
                         )
                    )
            }
    , required =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Builder", "Argument" ]
            , name = "required"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.var "a"
                         , Type.function
                             [ Type.var "a" ]
                             (Type.namedWith
                                [ "Graphql", "Internal", "Encode" ]
                                "Value"
                                []
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Builder", "Argument" ]
                              "Argument"
                              []
                         )
                    )
            }
    }