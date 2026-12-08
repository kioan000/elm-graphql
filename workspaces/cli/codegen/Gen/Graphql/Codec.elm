module Gen.Graphql.Codec exposing ( moduleName_, annotation_, make_ )

{-|
# Generated bindings for Graphql.Codec

@docs moduleName_, annotation_, make_
-}


import Elm
import Elm.Annotation as Type


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Codec" ]


annotation_ : { codec : Type.Annotation -> Type.Annotation }
annotation_ =
    { codec =
        \codecArg0 ->
            Type.alias
                moduleName_
                "Codec"
                [ codecArg0 ]
                (Type.record
                     [ ( "encoder"
                       , Type.function
                             [ Type.var "elmValue" ]
                             (Type.namedWith [ "Json", "Encode" ] "Value" [])
                       )
                     , ( "decoder"
                       , Type.namedWith
                             [ "Json", "Decode" ]
                             "Decoder"
                             [ Type.var "elmValue" ]
                       )
                     ]
                )
    }


make_ :
    { codec :
        { encoder : Elm.Expression, decoder : Elm.Expression } -> Elm.Expression
    }
make_ =
    { codec =
        \codec_args ->
            Elm.withType
                (Type.alias
                     [ "Graphql", "Codec" ]
                     "Codec"
                     [ Type.var "elmValue" ]
                     (Type.record
                          [ ( "encoder"
                            , Type.function
                                  [ Type.var "elmValue" ]
                                  (Type.namedWith
                                       [ "Json", "Encode" ]
                                       "Value"
                                       []
                                  )
                            )
                          , ( "decoder"
                            , Type.namedWith
                                  [ "Json", "Decode" ]
                                  "Decoder"
                                  [ Type.var "elmValue" ]
                            )
                          ]
                     )
                )
                (Elm.record
                     [ Tuple.pair "encoder" codec_args.encoder
                     , Tuple.pair "decoder" codec_args.decoder
                     ]
                )
    }