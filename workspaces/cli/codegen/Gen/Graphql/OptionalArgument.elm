module Gen.Graphql.OptionalArgument exposing
    ( moduleName_, fromMaybe, fromMaybeWithNull, map, annotation_, make_
    , caseOf_, call_, values_
    )

{-|
# Generated bindings for Graphql.OptionalArgument

@docs moduleName_, fromMaybe, fromMaybeWithNull, map, annotation_, make_
@docs caseOf_, call_, values_
-}


import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Case


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "OptionalArgument" ]


{-| Convert a `Maybe` to an OptionalArgument.

    fromMaybe (Just a) == Present a

    fromMaybe Nothing == Absent

fromMaybe: Maybe a -> Graphql.OptionalArgument.OptionalArgument a
-}
fromMaybe : Elm.Expression -> Elm.Expression
fromMaybe fromMaybeArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "OptionalArgument" ]
             , name = "fromMaybe"
             , annotation =
                 Just
                     (Type.function
                          [ Type.maybe (Type.var "a") ]
                          (Type.namedWith
                               [ "Graphql", "OptionalArgument" ]
                               "OptionalArgument"
                               [ Type.var "a" ]
                          )
                     )
             }
        )
        [ fromMaybeArg_ ]


{-| Convert a `Maybe` to an OptionalArgument, converting `Nothing` into
`Null` (rather than `Absent`). See `OptionalArgument.fromMaybe` for an alternative
which turns `Nothing` into `Absent`.

This can be handy if you are performing a mutation
where you want to "null out" some data in your API. Sending an `Absent` value
(i.e. omitting the optional argument) in the mutation arguments won't update
the value, but the server logic defines sending `null` as deleting the value.
Of course, this all depends on the custom logic you define in the resolvers in
your server's implementation of your API.

    fromMaybeWithNull (Just a) == Present a

    fromMaybeWithNull Nothing == Null

fromMaybeWithNull: Maybe a -> Graphql.OptionalArgument.OptionalArgument a
-}
fromMaybeWithNull : Elm.Expression -> Elm.Expression
fromMaybeWithNull fromMaybeWithNullArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "OptionalArgument" ]
             , name = "fromMaybeWithNull"
             , annotation =
                 Just
                     (Type.function
                          [ Type.maybe (Type.var "a") ]
                          (Type.namedWith
                               [ "Graphql", "OptionalArgument" ]
                               "OptionalArgument"
                               [ Type.var "a" ]
                          )
                     )
             }
        )
        [ fromMaybeWithNullArg_ ]


{-| Transform an OptionalArgument value with a given function.

map: 
    (a -> b)
    -> Graphql.OptionalArgument.OptionalArgument a
    -> Graphql.OptionalArgument.OptionalArgument b
-}
map : (Elm.Expression -> Elm.Expression) -> Elm.Expression -> Elm.Expression
map mapArg_ mapArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "OptionalArgument" ]
             , name = "map"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function [ Type.var "a" ] (Type.var "b")
                          , Type.namedWith
                              [ "Graphql", "OptionalArgument" ]
                              "OptionalArgument"
                              [ Type.var "a" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "OptionalArgument" ]
                               "OptionalArgument"
                               [ Type.var "b" ]
                          )
                     )
             }
        )
        [ Elm.functionReduced "mapUnpack" mapArg_, mapArg_0 ]


annotation_ : { optionalArgument : Type.Annotation -> Type.Annotation }
annotation_ =
    { optionalArgument =
        \optionalArgumentArg0 ->
            Type.namedWith
                [ "Graphql", "OptionalArgument" ]
                "OptionalArgument"
                [ optionalArgumentArg0 ]
    }


make_ :
    { present : Elm.Expression -> Elm.Expression
    , absent : Elm.Expression
    , null : Elm.Expression
    }
make_ =
    { present =
        \ar0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "OptionalArgument" ]
                     , name = "Present"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "OptionalArgument" ]
                                  "OptionalArgument"
                                  [ Type.var "a" ]
                             )
                     }
                )
                [ ar0 ]
    , absent =
        Elm.value
            { importFrom = [ "Graphql", "OptionalArgument" ]
            , name = "Absent"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Graphql", "OptionalArgument" ]
                         "OptionalArgument"
                         [ Type.var "a" ]
                    )
            }
    , null =
        Elm.value
            { importFrom = [ "Graphql", "OptionalArgument" ]
            , name = "Null"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Graphql", "OptionalArgument" ]
                         "OptionalArgument"
                         [ Type.var "a" ]
                    )
            }
    }


caseOf_ :
    { optionalArgument :
        Elm.Expression
        -> { present : Elm.Expression -> Elm.Expression
        , absent : Elm.Expression
        , null : Elm.Expression
        }
        -> Elm.Expression
    }
caseOf_ =
    { optionalArgument =
        \optionalArgumentExpression optionalArgumentTags ->
            Elm.Case.custom
                optionalArgumentExpression
                (Type.namedWith
                     [ "Graphql", "OptionalArgument" ]
                     "OptionalArgument"
                     [ Type.var "a" ]
                )
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "Present"
                       optionalArgumentTags.present |> Elm.Arg.item
                                                             (Elm.Arg.varWith
                                                                    "a"
                                                                    (Type.var
                                                                           "a"
                                                                    )
                                                             )
                    )
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType "Absent" optionalArgumentTags.absent)
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType "Null" optionalArgumentTags.null)
                    Basics.identity
                ]
    }


call_ :
    { fromMaybe : Elm.Expression -> Elm.Expression
    , fromMaybeWithNull : Elm.Expression -> Elm.Expression
    , map : Elm.Expression -> Elm.Expression -> Elm.Expression
    }
call_ =
    { fromMaybe =
        \fromMaybeArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "OptionalArgument" ]
                     , name = "fromMaybe"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.maybe (Type.var "a") ]
                                  (Type.namedWith
                                       [ "Graphql", "OptionalArgument" ]
                                       "OptionalArgument"
                                       [ Type.var "a" ]
                                  )
                             )
                     }
                )
                [ fromMaybeArg_ ]
    , fromMaybeWithNull =
        \fromMaybeWithNullArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "OptionalArgument" ]
                     , name = "fromMaybeWithNull"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.maybe (Type.var "a") ]
                                  (Type.namedWith
                                       [ "Graphql", "OptionalArgument" ]
                                       "OptionalArgument"
                                       [ Type.var "a" ]
                                  )
                             )
                     }
                )
                [ fromMaybeWithNullArg_ ]
    , map =
        \mapArg_ mapArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "OptionalArgument" ]
                     , name = "map"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "a" ]
                                      (Type.var "b")
                                  , Type.namedWith
                                      [ "Graphql", "OptionalArgument" ]
                                      "OptionalArgument"
                                      [ Type.var "a" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "OptionalArgument" ]
                                       "OptionalArgument"
                                       [ Type.var "b" ]
                                  )
                             )
                     }
                )
                [ mapArg_, mapArg_0 ]
    }


values_ :
    { fromMaybe : Elm.Expression
    , fromMaybeWithNull : Elm.Expression
    , map : Elm.Expression
    }
values_ =
    { fromMaybe =
        Elm.value
            { importFrom = [ "Graphql", "OptionalArgument" ]
            , name = "fromMaybe"
            , annotation =
                Just
                    (Type.function
                         [ Type.maybe (Type.var "a") ]
                         (Type.namedWith
                              [ "Graphql", "OptionalArgument" ]
                              "OptionalArgument"
                              [ Type.var "a" ]
                         )
                    )
            }
    , fromMaybeWithNull =
        Elm.value
            { importFrom = [ "Graphql", "OptionalArgument" ]
            , name = "fromMaybeWithNull"
            , annotation =
                Just
                    (Type.function
                         [ Type.maybe (Type.var "a") ]
                         (Type.namedWith
                              [ "Graphql", "OptionalArgument" ]
                              "OptionalArgument"
                              [ Type.var "a" ]
                         )
                    )
            }
    , map =
        Elm.value
            { importFrom = [ "Graphql", "OptionalArgument" ]
            , name = "map"
            , annotation =
                Just
                    (Type.function
                         [ Type.function [ Type.var "a" ] (Type.var "b")
                         , Type.namedWith
                             [ "Graphql", "OptionalArgument" ]
                             "OptionalArgument"
                             [ Type.var "a" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "OptionalArgument" ]
                              "OptionalArgument"
                              [ Type.var "b" ]
                         )
                    )
            }
    }