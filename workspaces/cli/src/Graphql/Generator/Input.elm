module Graphql.Generator.Input exposing (argumentEncoder, encoder)

{-| The encoder of a value that the generated code sends to the server, written
with elm-codegen: a field of an input object, or an argument. The code that
still writes text has the same in `Graphql.Generator.Decoder`.
-}

import Elm
import Elm.Arg
import Elm.Op
import Gen.Graphql.Internal.Encode as Encode
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Generator.TypeAnnotation as TypeAnnotation
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeReference(..))
import MyDebug


{-| The encoder of a field of an input object, a function to
`Graphql.Internal.Encode.Value`, without its nullability, which the field
handles. A nullable value inside it, such as an item of a list, is encoded with
`Encode.maybe`. Input objects are encoded with their encoder in the same module.
-}
encoder : Context -> Type.ReferrableType -> Elm.Expression
encoder context referrableType =
    referrableEncoder [] context referrableType


{-| The encoder of an argument of a field. A nullable argument is encoded with
`Encode.maybe`. Input objects are encoded with their encoder in the module
`InputObject`.
-}
argumentEncoder : Context -> TypeReference -> Elm.Expression
argumentEncoder context typeRef =
    typeEncoder (GeneratedModule.inputObject context) context typeRef


typeEncoder : List String -> Context -> TypeReference -> Elm.Expression
typeEncoder inputObjects context (TypeReference referrableType isNullable) =
    case isNullable of
        Type.Nullable ->
            Elm.apply Encode.values_.maybe [ referrableEncoder inputObjects context referrableType ]

        Type.NonNullable ->
            referrableEncoder inputObjects context referrableType


referrableEncoder : List String -> Context -> Type.ReferrableType -> Elm.Expression
referrableEncoder inputObjects context referrableType =
    case referrableType of
        Type.Scalar scalar ->
            scalarEncoder context scalar

        Type.List typeRef ->
            Elm.apply Encode.values_.list [ typeEncoder inputObjects context typeRef ]

        Type.EnumRef enumName ->
            Elm.apply Encode.values_.enum [ enumToString context enumName ]

        Type.InputObjectRef inputObjectName ->
            Elm.value { importFrom = inputObjects, name = "encode" ++ ClassCaseName.normalized inputObjectName, annotation = Nothing }

        Type.ObjectRef _ ->
            MyDebug.crash "I don't expect to see object references as argument types."

        Type.InterfaceRef _ ->
            MyDebug.crash "Interfaces are never valid inputs https://spec.graphql.org/October2016/#sec-Interfaces"

        Type.UnionRef _ ->
            MyDebug.crash "Unions are never valid inputs https://spec.graphql.org/October2016/#sec-Unions"


scalarEncoder : Context -> Scalar.Scalar -> Elm.Expression
scalarEncoder context scalar =
    case scalar of
        Scalar.String ->
            Encode.values_.string

        Scalar.Boolean ->
            Encode.values_.bool

        Scalar.Int ->
            Encode.values_.int

        Scalar.Float ->
            Encode.values_.float

        Scalar.Custom customScalarName ->
            customScalarEncoder context customScalarName


{-| The encoder of a custom scalar, from the codecs of the module of codecs:
`codecs |> Api.Scalar.unwrapEncoder (\codecs -> codecs.codecId)`. elm-codegen
cannot write the accessor `.codecId`.
-}
customScalarEncoder : Context -> ClassCaseName -> Elm.Expression
customScalarEncoder context customScalarName =
    Elm.value { importFrom = TypeAnnotation.scalarCodecsModule context, name = "codecs", annotation = Nothing }
        |> Elm.Op.pipe
            (Elm.apply
                (Elm.value { importFrom = context.apiSubmodule ++ [ "Scalar" ], name = "unwrapEncoder", annotation = Nothing })
                [ Elm.fn (Elm.Arg.var "codecs") (Elm.get ("codec" ++ ClassCaseName.normalized customScalarName)) ]
            )


enumToString : Context -> ClassCaseName -> Elm.Expression
enumToString context enumName =
    Elm.value { importFrom = GeneratedModule.enum context enumName, name = "toString", annotation = Nothing }
