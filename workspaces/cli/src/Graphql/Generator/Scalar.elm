module Graphql.Generator.Scalar exposing (generate)

{-| The module Scalar under the base module. Each custom scalar gets a type that
wraps its string, and a codec. `Codecs` holds one codec for each scalar, with
the type that the user chooses for it: `defaultCodecs` keeps the types of this
module, and a module of codecs written by hand (`--scalar-codecs`) builds its
own with `defineCodecs`. With no custom scalar, it has a placeholder.
-}

import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Op
import Gen.Graphql.Codec as Codec
import Gen.Graphql.Internal.Builder.Object as Object
import Gen.Graphql.Internal.Encode
import Gen.Json.Decode as Decode
import Gen.Json.Encode as Encode
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


generate : List String -> List TypeDefinition -> ( List String, String )
generate apiSubmodule typeDefs =
    let
        moduleName : List String
        moduleName =
            apiSubmodule ++ [ "Scalar" ]
    in
    ( moduleName
    , typeDefs
        |> List.filterMap customScalar
        |> List.map ClassCaseName.normalized
        |> withVariables
        |> declarations
        |> GeneratedImports.file moduleName imports
    )


imports : List GeneratedImports.Import
imports =
    [ GeneratedImports.builderObject
    , GeneratedImports.jsonDecode
    , GeneratedImports.jsonEncode
    , GeneratedImports.codec
    ]


declarations : List Scalar -> List Elm.Declaration
declarations scalars =
    case scalars of
        [] ->
            [ placeholder ]

        _ ->
            [ Elm.docs "# Types"
            , Elm.group (List.map (.name >> scalarType) scalars)
            , Elm.docs "# Codecs"
            , Elm.group
                [ codecsType scalars
                , rawCodecs scalars
                , defaultCodecs scalars
                , defineCodecs scalars
                , unwrapCodecs scalars
                , unwrapEncoder scalars
                ]
            ]


{-| The type of a scalar, which wraps the string the server sends.
-}
scalarType : String -> Elm.Declaration
scalarType scalar =
    Elm.customType scalar [ Elm.variantWith scalar [ Type.string ] ]
        |> Elm.exposeConstructor


{-| A custom scalar: the name of its type, and the type variable of the type
the user chooses for it in `Codecs`.
-}
type alias Scalar =
    { name : String
    , variable : String
    }


{-| The scalars, with their type variables: `value` and the name, `valueId`.
elm-codegen drops the underscores of type variables, so `valueY_` would be
`valueY`, the variable of `Y`: the name loses its underscores here, and a
variable that is already taken gets a number.
-}
withVariables : List String -> List Scalar
withVariables names =
    names
        |> List.foldl
            (\name ( taken, scalars ) ->
                let
                    variable : String
                    variable =
                        freeVariable taken ("value" ++ String.filter Char.isAlphaNum name) 1
                in
                ( variable :: taken, scalars ++ [ { name = name, variable = variable } ] )
            )
            ( [], [] )
        |> Tuple.second


freeVariable : List String -> String -> Int -> String
freeVariable taken base number =
    let
        candidate : String
        candidate =
            if number == 1 then
                base

            else
                base ++ String.fromInt number
    in
    if List.member candidate taken then
        freeVariable taken base (number + 1)

    else
        candidate


{-| The record of the codecs, one for each scalar: `codecId : Codec valueId`.
-}
codecsRecord : List Scalar -> Type.Annotation
codecsRecord scalars =
    scalars
        |> List.map (\scalar -> ( "codec" ++ scalar.name, Codec.annotation_.codec (Type.var scalar.variable) ))
        |> Type.record


{-| `Codecs` applied to the given types, one for each scalar.
-}
codecsOf : List Type.Annotation -> Type.Annotation
codecsOf =
    Type.namedWith [] "Codecs"


{-| `Codecs` applied to the type variable of each scalar.
-}
codecsOfVariables : List Scalar -> Type.Annotation
codecsOfVariables scalars =
    List.map (.variable >> Type.var) scalars |> codecsOf


rawCodecsOf : List Type.Annotation -> Type.Annotation
rawCodecsOf =
    Type.namedWith [] "RawCodecs"


{-| `Codecs`, exposed without its constructor: only `defineCodecs` builds one.
-}
codecsType : List Scalar -> Elm.Declaration
codecsType scalars =
    Elm.customTypeWith "Codecs"
        (List.map .variable scalars)
        [ Elm.variantWith "Codecs" [ List.map (.variable >> Type.var) scalars |> rawCodecsOf ] ]
        |> Elm.expose


rawCodecs : List Scalar -> Elm.Declaration
rawCodecs scalars =
    codecsRecord scalars
        |> Elm.aliasWith "RawCodecs" (List.map .variable scalars)


defineCodecs : List Scalar -> Elm.Declaration
defineCodecs scalars =
    Elm.fn (Elm.Arg.var "definitions") (\definitions -> Elm.apply (Elm.val "Codecs") [ definitions ])
        |> Elm.withType (Type.function [ codecsRecord scalars ] (codecsOfVariables scalars))
        |> Elm.declaration "defineCodecs"
        |> Elm.expose


{-| The pattern of the constructor of `Codecs`.
-}
unwrappedCodecsArg : Elm.Arg Elm.Expression
unwrappedCodecsArg =
    Elm.Arg.customType "Codecs" identity
        |> Elm.Arg.item (Elm.Arg.var "unwrappedCodecs")


unwrapCodecs : List Scalar -> Elm.Declaration
unwrapCodecs scalars =
    Elm.fn unwrappedCodecsArg identity
        |> Elm.withType (Type.function [ codecsOfVariables scalars ] (codecsRecord scalars))
        |> Elm.declaration "unwrapCodecs"
        |> Elm.expose


{-| The encoder of one scalar, from its getter in the codecs. elm-codegen
cannot write `>>`, so the encoder takes the value as a third argument.
-}
unwrapEncoder : List Scalar -> Elm.Declaration
unwrapEncoder scalars =
    Elm.fn3 (Elm.Arg.var "getter")
        unwrappedCodecsArg
        (Elm.Arg.var "value")
        (\getter unwrappedCodecs value ->
            Elm.apply (Elm.apply getter [ unwrappedCodecs ] |> Elm.get "encoder") [ value ]
                |> Gen.Graphql.Internal.Encode.fromJson
        )
        |> Elm.withType
            (Type.function
                [ Type.function [ List.map (.variable >> Type.var) scalars |> rawCodecsOf ] (Codec.annotation_.codec (Type.var "getterValue"))
                , codecsOfVariables scalars
                , Type.var "getterValue"
                ]
                Gen.Graphql.Internal.Encode.annotation_.value
            )
        |> Elm.declaration "unwrapEncoder"
        |> Elm.expose


{-| The codecs of the types of this module: a scalar is its string.
-}
defaultCodecs : List Scalar -> Elm.Declaration
defaultCodecs scalars =
    scalars
        |> List.map (\scalar -> ( "codec" ++ scalar.name, defaultCodec scalar.name ))
        |> Elm.record
        |> Elm.withType (List.map (.name >> Type.named []) scalars |> rawCodecsOf)
        |> Elm.declaration "defaultCodecs"
        |> Elm.expose


defaultCodec : String -> Elm.Expression
defaultCodec scalar =
    Elm.record
        [ ( "encoder"
          , Elm.fn (Elm.Arg.customType scalar identity |> Elm.Arg.item (Elm.Arg.var "raw")) Encode.call_.string
          )
        , ( "decoder"
          , Object.scalarDecoder |> Elm.Op.pipe (Elm.apply Decode.values_.map [ Elm.val scalar ])
          )
        ]


placeholder : Elm.Declaration
placeholder =
    Elm.string ""
        |> Elm.withType Type.string
        |> Elm.declaration "placeholder"
        |> Elm.expose


{-| The name of a scalar of the schema that is not one of the scalars that
GraphQL defines. `ID` is not left out: it has a type and a codec.
-}
customScalar : TypeDefinition -> Maybe ClassCaseName
customScalar (TypeDefinition name definableType _) =
    case definableType of
        Type.ScalarType ->
            if List.member (ClassCaseName.raw name) builtInNames then
                Nothing

            else
                Just name

        _ ->
            Nothing


builtInNames : List String
builtInNames =
    [ "Boolean"
    , "String"
    , "Int"
    , "Float"
    ]
