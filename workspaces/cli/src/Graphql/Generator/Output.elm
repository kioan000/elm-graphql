module Graphql.Generator.Output exposing (compositeDecoder, decoder)

{-| The decoder of a value that the server sends, written with elm-codegen. The
code that still writes text has the same in `Graphql.Generator.Decoder`.

A decoder is a base decoder, then the decoders that wrap it, from the inside
out: `Decode.nullable` for a nullable value, `Decode.list` for a list.

-}

import Elm
import Elm.Arg
import Elm.Op
import Gen.Json.Decode as Decode
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Generator.TypeAnnotation as TypeAnnotation
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeReference(..))
import MyDebug


{-| The decoder of a scalar or an enum, such as
`Decode.string |> Decode.nullable`.
-}
decoder : Context -> TypeReference -> Elm.Expression
decoder context typeRef =
    let
        ( base, wrappers ) =
            parts context typeRef
    in
    List.foldl Elm.Op.pipe (Maybe.withDefault Elm.unit base) wrappers


{-| What turns the decoder of the selection in an object, an interface or a
union into the decoder of the field: `Basics.identity` for a field of that
type, or a function that wraps the decoder for a list or a nullable value,
such as `\decoder -> decoder |> Decode.nullable`.
-}
compositeDecoder : Context -> TypeReference -> Elm.Expression
compositeDecoder context typeRef =
    case parts context typeRef of
        ( _, [] ) ->
            Elm.value { importFrom = [ "Basics" ], name = "identity", annotation = Nothing }

        ( _, wrappers ) ->
            Elm.fn (Elm.Arg.var "decoder") (\inner -> List.foldl Elm.Op.pipe inner wrappers)


{-| The base decoder, `Nothing` for a composite type, and the wrappers.
-}
parts : Context -> TypeReference -> ( Maybe Elm.Expression, List Elm.Expression )
parts context (TypeReference referrableType isNullable) =
    let
        ( base, wrappers ) =
            referrableParts context referrableType
    in
    case isNullable of
        Type.Nullable ->
            ( base, wrappers ++ [ Decode.values_.nullable ] )

        Type.NonNullable ->
            ( base, wrappers )


referrableParts : Context -> Type.ReferrableType -> ( Maybe Elm.Expression, List Elm.Expression )
referrableParts context referrableType =
    case referrableType of
        Type.Scalar scalar ->
            ( Just (scalarDecoder context scalar), [] )

        Type.List typeRef ->
            parts context typeRef
                |> Tuple.mapSecond (\wrappers -> wrappers ++ [ Decode.values_.list ])

        Type.ObjectRef _ ->
            ( Nothing, [] )

        Type.InterfaceRef _ ->
            ( Nothing, [] )

        Type.UnionRef _ ->
            ( Nothing, [] )

        Type.EnumRef enumName ->
            ( Just (Elm.value { importFrom = GeneratedModule.enum context enumName, name = "decoder", annotation = Nothing }), [] )

        Type.InputObjectRef _ ->
            MyDebug.crash "Input objects are only for input not responses, shouldn't need decoder."


scalarDecoder : Context -> Scalar.Scalar -> Elm.Expression
scalarDecoder context scalar =
    case scalar of
        Scalar.String ->
            Decode.string

        Scalar.Boolean ->
            Decode.bool

        Scalar.Int ->
            Decode.int

        Scalar.Float ->
            Decode.float

        Scalar.Custom customScalarName ->
            customScalarDecoder context customScalarName


{-| The decoder of a custom scalar, from the codecs of the module of codecs:
`(Api.Scalar.unwrapCodecs codecs).codecId.decoder`. elm-codegen cannot write
the accessors `.codecId` and `.decoder`.
-}
customScalarDecoder : Context -> ClassCaseName -> Elm.Expression
customScalarDecoder context customScalarName =
    Elm.value { importFrom = TypeAnnotation.scalarCodecsModule context, name = "codecs", annotation = Nothing }
        |> Elm.Op.pipe (Elm.value { importFrom = context.apiSubmodule ++ [ "Scalar" ], name = "unwrapCodecs", annotation = Nothing })
        |> Elm.get ("codec" ++ ClassCaseName.normalized customScalarName)
        |> Elm.get "decoder"
