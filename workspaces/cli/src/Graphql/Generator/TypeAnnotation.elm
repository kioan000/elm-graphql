module Graphql.Generator.TypeAnnotation exposing (inputObjectField, scalarCodecsModule, value)

{-| The Elm type of a GraphQL type, written with elm-codegen. The code that still
writes text has the same in `Graphql.Generator.Decoder`.
-}

import Elm.Annotation as Type
import Gen.Graphql.OptionalArgument as OptionalArgument
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeReference(..))
import ModuleName


{-| The type of a value that the server sends, or of an argument: a nullable
value is a `Maybe`, and an object, an interface or a union is the type
variable `decodesTo`, the type of what the user selects in it.
-}
value : Context -> TypeReference -> Type.Annotation
value context typeRef =
    annotation { nullable = Type.maybe, inputObjects = GeneratedModule.inputObject context } context typeRef


{-| The type of a field of an input object. A nullable field is an
`OptionalArgument`, but inside a list a nullable value is a `Maybe`. Input
objects are written without their module, since they are in the same one.
-}
inputObjectField : Context -> TypeReference -> Type.Annotation
inputObjectField context typeRef =
    annotation { nullable = OptionalArgument.annotation_.optionalArgument, inputObjects = [] } context typeRef


type alias Options =
    { nullable : Type.Annotation -> Type.Annotation
    , inputObjects : List String
    }


annotation : Options -> Context -> TypeReference -> Type.Annotation
annotation options context (TypeReference referrableType isNullable) =
    case isNullable of
        Type.Nullable ->
            options.nullable (referrableAnnotation options context referrableType)

        Type.NonNullable ->
            referrableAnnotation options context referrableType


referrableAnnotation : Options -> Context -> Type.ReferrableType -> Type.Annotation
referrableAnnotation options context referrableType =
    case referrableType of
        Type.Scalar scalar ->
            scalarAnnotation context scalar

        Type.List typeRef ->
            annotation { options | nullable = Type.maybe } context typeRef |> Type.list

        Type.ObjectRef _ ->
            Type.var "decodesTo"

        Type.InterfaceRef _ ->
            Type.var "decodesTo"

        Type.UnionRef _ ->
            Type.var "decodesTo"

        Type.EnumRef enumName ->
            Type.named (GeneratedModule.enum context enumName) (ClassCaseName.normalized enumName)

        Type.InputObjectRef inputObjectName ->
            Type.named options.inputObjects (ClassCaseName.normalized inputObjectName)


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


{-| The module of the codecs of custom scalars: the one of `--scalar-codecs`, or
the generated `ScalarCodecs`.
-}
scalarCodecsModule : Context -> List String
scalarCodecsModule context =
    context.scalarCodecsModule
        |> Maybe.map ModuleName.toList
        |> Maybe.withDefault (context.apiSubmodule ++ [ "ScalarCodecs" ])
