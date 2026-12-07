module Graphql.Generator.Input exposing (annotation, encoder)

{-| The type and the encoder of a value that the generated code sends to the
server, written with elm-codegen: the fields of input objects. The code that
still writes text has the same in `Graphql.Generator.Decoder`.
-}

import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Op
import Gen.Graphql.Internal.Encode as Encode
import Gen.Graphql.OptionalArgument as OptionalArgument
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeReference(..))
import ModuleName
import MyDebug


{-| The type of a field of an input object. A nullable field is an
`OptionalArgument`; inside a list, a nullable value is a `Maybe`. Input objects
are written without their module, since they are in the same one.
-}
annotation : Context -> TypeReference -> Type.Annotation
annotation context typeRef =
    annotationWith OptionalArgument.annotation_.optionalArgument context typeRef


annotationWith : (Type.Annotation -> Type.Annotation) -> Context -> TypeReference -> Type.Annotation
annotationWith nullable context (TypeReference referrableType isNullable) =
    referrableAnnotation context referrableType
        |> whenNullable isNullable nullable


referrableAnnotation : Context -> Type.ReferrableType -> Type.Annotation
referrableAnnotation context referrableType =
    case referrableType of
        Type.Scalar scalar ->
            scalarAnnotation context scalar

        Type.List typeRef ->
            annotationWith Type.maybe context typeRef |> Type.list

        Type.ObjectRef _ ->
            Type.var "decodesTo"

        Type.InterfaceRef _ ->
            Type.var "decodesTo"

        Type.UnionRef _ ->
            Type.var "decodesTo"

        Type.EnumRef enumName ->
            Type.named (GeneratedModule.enum context enumName) (ClassCaseName.normalized enumName)

        Type.InputObjectRef inputObjectName ->
            Type.named [] (ClassCaseName.normalized inputObjectName)


scalarAnnotation : Context -> Scalar.Scalar -> Type.Annotation
scalarAnnotation context scalar =
    case scalar of
        Scalar.String ->
            Type.string

        Scalar.Boolean ->
            Type.bool

        Scalar.Int ->
            Type.int

        Scalar.Float ->
            Type.float

        Scalar.Custom customScalarName ->
            Type.named (scalarCodecsModule context) (ClassCaseName.normalized customScalarName)


whenNullable : Type.IsNullable -> (a -> a) -> a -> a
whenNullable isNullable wrap value =
    case isNullable of
        Type.Nullable ->
            wrap value

        Type.NonNullable ->
            value


{-| The encoder of a value of a field of an input object, a function to
`Graphql.Internal.Encode.Value`. A nullable value inside it, such as an item of
a list, is encoded with `Encode.maybe`. Input objects are encoded with their
encoder in the same module.
-}
encoder : Context -> Type.ReferrableType -> Elm.Expression
encoder context referrableType =
    referrableEncoder context referrableType


typeEncoder : Context -> TypeReference -> Elm.Expression
typeEncoder context (TypeReference referrableType isNullable) =
    referrableEncoder context referrableType
        |> whenNullable isNullable (\inner -> Elm.apply Encode.values_.maybe [ inner ])


referrableEncoder : Context -> Type.ReferrableType -> Elm.Expression
referrableEncoder context referrableType =
    case referrableType of
        Type.Scalar scalar ->
            scalarEncoder context scalar

        Type.List typeRef ->
            Elm.apply Encode.values_.list [ typeEncoder context typeRef ]

        Type.EnumRef enumName ->
            Elm.apply Encode.values_.enum [ enumToString context enumName ]

        Type.InputObjectRef inputObjectName ->
            Elm.val ("encode" ++ ClassCaseName.normalized inputObjectName)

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
    Elm.value { importFrom = scalarCodecsModule context, name = "codecs", annotation = Nothing }
        |> Elm.Op.pipe
            (Elm.apply
                (Elm.value { importFrom = context.apiSubmodule ++ [ "Scalar" ], name = "unwrapEncoder", annotation = Nothing })
                [ Elm.fn (Elm.Arg.var "codecs") (Elm.get ("codec" ++ ClassCaseName.normalized customScalarName)) ]
            )


enumToString : Context -> ClassCaseName -> Elm.Expression
enumToString context enumName =
    Elm.value { importFrom = GeneratedModule.enum context enumName, name = "toString", annotation = Nothing }


{-| The module of the codecs of custom scalars: the one of `--scalar-codecs`, or
the generated `ScalarCodecs`.
-}
scalarCodecsModule : Context -> List String
scalarCodecsModule context =
    context.scalarCodecsModule
        |> Maybe.map ModuleName.toList
        |> Maybe.withDefault (context.apiSubmodule ++ [ "ScalarCodecs" ])
