module Gen.Graphql.Internal.Encode exposing
    ( moduleName_, null, bool, enum, int, list
    , string, object, maybe, maybeObject, optional, float, fromJson
    , serialize, annotation_, call_, values_
    )

{-|
# Generated bindings for Graphql.Internal.Encode

@docs moduleName_, null, bool, enum, int, list
@docs string, object, maybe, maybeObject, optional, float
@docs fromJson, serialize, annotation_, call_, values_
-}


import Elm
import Elm.Annotation as Type


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Internal", "Encode" ]


{-| Encode null

null: Graphql.Internal.Encode.Value
-}
null : Elm.Expression
null =
    Elm.value
        { importFrom = [ "Graphql", "Internal", "Encode" ]
        , name = "null"
        , annotation =
            Just (Type.namedWith [ "Graphql", "Internal", "Encode" ] "Value" [])
        }


{-| Encode a bool

bool: Bool -> Graphql.Internal.Encode.Value
-}
bool : Bool -> Elm.Expression
bool boolArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "bool"
             , annotation =
                 Just
                     (Type.function
                          [ Type.bool ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.bool boolArg_ ]


{-| Encode an enum. The first argument is the toString function for that enum.

enum: (a -> String) -> a -> Graphql.Internal.Encode.Value
-}
enum : (Elm.Expression -> Elm.Expression) -> Elm.Expression -> Elm.Expression
enum enumArg_ enumArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "enum"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function [ Type.var "a" ] Type.string
                          , Type.var "a"
                          ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.functionReduced "enumUnpack" enumArg_, enumArg_0 ]


{-| Encode an int

int: Int -> Graphql.Internal.Encode.Value
-}
int : Int -> Elm.Expression
int intArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "int"
             , annotation =
                 Just
                     (Type.function
                          [ Type.int ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.int intArg_ ]


{-| Encode a list of Values

list: (a -> Graphql.Internal.Encode.Value) -> List a -> Graphql.Internal.Encode.Value
-}
list :
    (Elm.Expression -> Elm.Expression) -> List Elm.Expression -> Elm.Expression
list listArg_ listArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "list"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "a" ]
                              (Type.namedWith
                                 [ "Graphql", "Internal", "Encode" ]
                                 "Value"
                                 []
                              )
                          , Type.list (Type.var "a")
                          ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.functionReduced "listUnpack" listArg_, Elm.list listArg_0 ]


{-| Encode a string

string: String -> Graphql.Internal.Encode.Value
-}
string : String -> Elm.Expression
string stringArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "string"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.string stringArg_ ]


{-| Encode a list of key-value pairs into an object

object: List ( String, Graphql.Internal.Encode.Value ) -> Graphql.Internal.Encode.Value
-}
object : List Elm.Expression -> Elm.Expression
object objectArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "object"
             , annotation =
                 Just
                     (Type.function
                          [ Type.list
                              (Type.tuple
                                 Type.string
                                 (Type.namedWith
                                    [ "Graphql", "Internal", "Encode" ]
                                    "Value"
                                    []
                                 )
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.list objectArg_ ]


{-| Encode a Maybe. Uses encoder for `Just`, or `Encode.null` for `Nothing`.

maybe: (a -> Graphql.Internal.Encode.Value) -> Maybe a -> Graphql.Internal.Encode.Value
-}
maybe : (Elm.Expression -> Elm.Expression) -> Elm.Expression -> Elm.Expression
maybe maybeArg_ maybeArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "maybe"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.var "a" ]
                              (Type.namedWith
                                 [ "Graphql", "Internal", "Encode" ]
                                 "Value"
                                 []
                              )
                          , Type.maybe (Type.var "a")
                          ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.functionReduced "maybeUnpack" maybeArg_, maybeArg_0 ]


{-| Encode a list of key-value pairs into an object

maybeObject: 
    List ( String, Maybe Graphql.Internal.Encode.Value )
    -> Graphql.Internal.Encode.Value
-}
maybeObject : List Elm.Expression -> Elm.Expression
maybeObject maybeObjectArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "maybeObject"
             , annotation =
                 Just
                     (Type.function
                          [ Type.list
                              (Type.tuple
                                 Type.string
                                 (Type.maybe
                                    (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                    )
                                 )
                              )
                          ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.list maybeObjectArg_ ]


{-| Encode a list of key-value pairs into an object

optional: 
    Graphql.OptionalArgument.OptionalArgument a
    -> (a -> Graphql.Internal.Encode.Value)
    -> Maybe Graphql.Internal.Encode.Value
-}
optional :
    Elm.Expression -> (Elm.Expression -> Elm.Expression) -> Elm.Expression
optional optionalArg_ optionalArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "optional"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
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
                                    [ "Graphql", "Internal", "Encode" ]
                                    "Value"
                                    []
                               )
                          )
                     )
             }
        )
        [ optionalArg_, Elm.functionReduced "optionalUnpack" optionalArg_0 ]


{-| Encode a float

float: Float -> Graphql.Internal.Encode.Value
-}
float : Float -> Elm.Expression
float floatArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "float"
             , annotation =
                 Just
                     (Type.function
                          [ Type.float ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ Elm.float floatArg_ ]


{-| Encode directly from `Json.Encode.Value`. For internal use by
custom scalar codecs.

fromJson: Json.Encode.Value -> Graphql.Internal.Encode.Value
-}
fromJson : Elm.Expression -> Elm.Expression
fromJson fromJsonArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "fromJson"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith [ "Json", "Encode" ] "Value" [] ]
                          (Type.namedWith
                               [ "Graphql", "Internal", "Encode" ]
                               "Value"
                               []
                          )
                     )
             }
        )
        [ fromJsonArg_ ]


{-| Low-level function for serializing a `Graphql.Internal.Encode.Value`s.

serialize: Graphql.Internal.Encode.Value -> String
-}
serialize : Elm.Expression -> Elm.Expression
serialize serializeArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Internal", "Encode" ]
             , name = "serialize"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                          ]
                          Type.string
                     )
             }
        )
        [ serializeArg_ ]


annotation_ : { value : Type.Annotation }
annotation_ =
    { value = Type.namedWith [ "Graphql", "Internal", "Encode" ] "Value" [] }


call_ :
    { bool : Elm.Expression -> Elm.Expression
    , enum : Elm.Expression -> Elm.Expression -> Elm.Expression
    , int : Elm.Expression -> Elm.Expression
    , list : Elm.Expression -> Elm.Expression -> Elm.Expression
    , string : Elm.Expression -> Elm.Expression
    , object : Elm.Expression -> Elm.Expression
    , maybe : Elm.Expression -> Elm.Expression -> Elm.Expression
    , maybeObject : Elm.Expression -> Elm.Expression
    , optional : Elm.Expression -> Elm.Expression -> Elm.Expression
    , float : Elm.Expression -> Elm.Expression
    , fromJson : Elm.Expression -> Elm.Expression
    , serialize : Elm.Expression -> Elm.Expression
    }
call_ =
    { bool =
        \boolArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "bool"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.bool ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ boolArg_ ]
    , enum =
        \enumArg_ enumArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "enum"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function [ Type.var "a" ] Type.string
                                  , Type.var "a"
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ enumArg_, enumArg_0 ]
    , int =
        \intArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "int"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.int ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ intArg_ ]
    , list =
        \listArg_ listArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "list"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "a" ]
                                      (Type.namedWith
                                         [ "Graphql", "Internal", "Encode" ]
                                         "Value"
                                         []
                                      )
                                  , Type.list (Type.var "a")
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ listArg_, listArg_0 ]
    , string =
        \stringArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "string"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ stringArg_ ]
    , object =
        \objectArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "object"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.list
                                      (Type.tuple
                                         Type.string
                                         (Type.namedWith
                                            [ "Graphql", "Internal", "Encode" ]
                                            "Value"
                                            []
                                         )
                                      )
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ objectArg_ ]
    , maybe =
        \maybeArg_ maybeArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "maybe"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "a" ]
                                      (Type.namedWith
                                         [ "Graphql", "Internal", "Encode" ]
                                         "Value"
                                         []
                                      )
                                  , Type.maybe (Type.var "a")
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ maybeArg_, maybeArg_0 ]
    , maybeObject =
        \maybeObjectArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "maybeObject"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.list
                                      (Type.tuple
                                         Type.string
                                         (Type.maybe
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
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ maybeObjectArg_ ]
    , optional =
        \optionalArg_ optionalArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "optional"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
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
                                            [ "Graphql", "Internal", "Encode" ]
                                            "Value"
                                            []
                                       )
                                  )
                             )
                     }
                )
                [ optionalArg_, optionalArg_0 ]
    , float =
        \floatArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "float"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.float ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ floatArg_ ]
    , fromJson =
        \fromJsonArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "fromJson"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Json", "Encode" ]
                                      "Value"
                                      []
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Internal", "Encode" ]
                                       "Value"
                                       []
                                  )
                             )
                     }
                )
                [ fromJsonArg_ ]
    , serialize =
        \serializeArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Internal", "Encode" ]
                     , name = "serialize"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "Internal", "Encode" ]
                                      "Value"
                                      []
                                  ]
                                  Type.string
                             )
                     }
                )
                [ serializeArg_ ]
    }


values_ :
    { null : Elm.Expression
    , bool : Elm.Expression
    , enum : Elm.Expression
    , int : Elm.Expression
    , list : Elm.Expression
    , string : Elm.Expression
    , object : Elm.Expression
    , maybe : Elm.Expression
    , maybeObject : Elm.Expression
    , optional : Elm.Expression
    , float : Elm.Expression
    , fromJson : Elm.Expression
    , serialize : Elm.Expression
    }
values_ =
    { null =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "null"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Graphql", "Internal", "Encode" ]
                         "Value"
                         []
                    )
            }
    , bool =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "bool"
            , annotation =
                Just
                    (Type.function
                         [ Type.bool ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , enum =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "enum"
            , annotation =
                Just
                    (Type.function
                         [ Type.function [ Type.var "a" ] Type.string
                         , Type.var "a"
                         ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , int =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "int"
            , annotation =
                Just
                    (Type.function
                         [ Type.int ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , list =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "list"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "a" ]
                             (Type.namedWith
                                [ "Graphql", "Internal", "Encode" ]
                                "Value"
                                []
                             )
                         , Type.list (Type.var "a")
                         ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , string =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "string"
            , annotation =
                Just
                    (Type.function
                         [ Type.string ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , object =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "object"
            , annotation =
                Just
                    (Type.function
                         [ Type.list
                             (Type.tuple
                                Type.string
                                (Type.namedWith
                                   [ "Graphql", "Internal", "Encode" ]
                                   "Value"
                                   []
                                )
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , maybe =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "maybe"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.var "a" ]
                             (Type.namedWith
                                [ "Graphql", "Internal", "Encode" ]
                                "Value"
                                []
                             )
                         , Type.maybe (Type.var "a")
                         ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , maybeObject =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "maybeObject"
            , annotation =
                Just
                    (Type.function
                         [ Type.list
                             (Type.tuple
                                Type.string
                                (Type.maybe
                                   (Type.namedWith
                                      [ "Graphql", "Internal", "Encode" ]
                                      "Value"
                                      []
                                   )
                                )
                             )
                         ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , optional =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "optional"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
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
                                   [ "Graphql", "Internal", "Encode" ]
                                   "Value"
                                   []
                              )
                         )
                    )
            }
    , float =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "float"
            , annotation =
                Just
                    (Type.function
                         [ Type.float ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , fromJson =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "fromJson"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith [ "Json", "Encode" ] "Value" [] ]
                         (Type.namedWith
                              [ "Graphql", "Internal", "Encode" ]
                              "Value"
                              []
                         )
                    )
            }
    , serialize =
        Elm.value
            { importFrom = [ "Graphql", "Internal", "Encode" ]
            , name = "serialize"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "Internal", "Encode" ]
                             "Value"
                             []
                         ]
                         Type.string
                    )
            }
    }