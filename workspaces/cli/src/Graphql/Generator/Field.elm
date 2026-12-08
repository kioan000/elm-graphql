module Graphql.Generator.Field exposing (forObject, typeName)

{-| The declarations of a field of an object, written with elm-codegen: a
function that gives its `SelectionSet`, and the record types of its required
and optional arguments, when it has some.

The function takes, in this order, a function that fills the optional
arguments, the record of the required ones, and, for a field of an object, an
interface or a union, the selection in it.

-}

import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Let
import Elm.Op
import Gen.Graphql.Internal.Builder.Argument as Argument
import Gen.Graphql.Internal.Builder.Object as Object
import Gen.Graphql.OptionalArgument as OptionalArgument
import Gen.Graphql.SelectionSet as SelectionSet
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.DocComment as DocComment
import Graphql.Generator.Input as Input
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Generator.Output as Output
import Graphql.Generator.TypeAnnotation as TypeAnnotation
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Scalar as Scalar
import Graphql.Parser.Type as Type exposing (TypeReference(..))
import ModuleName
import MyDebug
import String.Extra


{-| The declarations of a field of the object or the interface with the given
scope type, such as `Api.Object.Human`: its function, then the types of its
arguments, in one group of the documentation of the module.
-}
forObject : Context -> ( List String, String ) -> Type.Field -> List Elm.Declaration
forObject context scope field =
    [ Elm.group (selection context scope field :: argumentAliases context field) ]


{-| An argument of the function of a field: its type and its pattern.
-}
type alias Argument =
    ( Type.Annotation, Elm.Arg Elm.Expression )


required : Type.Field -> List Type.Arg
required field =
    List.filter (.typeRef >> isNullable >> not) field.args


optional : Type.Field -> List Type.Arg
optional field =
    List.filter (.typeRef >> isNullable) field.args


isNullable : TypeReference -> Bool
isNullable (TypeReference _ nullable) =
    nullable == Type.Nullable


{-| The prefix of the record types of the arguments: the GraphQL name of the
field, as a type name.
-}
aliasPrefix : Type.Field -> String
aliasPrefix field =
    String.Extra.classify (CamelCaseName.raw field.name)


argumentAliases : Context -> Type.Field -> List Elm.Declaration
argumentAliases context field =
    [ when (required field /= [])
        (required field
            |> List.map (\arg -> ( CamelCaseName.normalized arg.name, TypeAnnotation.value context arg.typeRef ))
            |> Type.record
            |> Elm.alias (aliasPrefix field ++ "RequiredArguments")
            |> Elm.expose
        )
    , when (optional field /= [])
        (optional field
            |> List.map (\arg -> ( CamelCaseName.normalized arg.name, OptionalArgument.annotation_.optionalArgument (TypeAnnotation.value context (nonNullable arg.typeRef)) ))
            |> Type.record
            |> Elm.alias (aliasPrefix field ++ "OptionalArguments")
            |> Elm.expose
        )
    ]
        |> List.filterMap identity


nonNullable : TypeReference -> TypeReference
nonNullable (TypeReference referrableType _) =
    TypeReference referrableType Type.NonNullable


{-| The function of a field.
-}
selection : Context -> ( List String, String ) -> Type.Field -> Elm.Declaration
selection context scope field =
    let
        arguments : List Argument
        arguments =
            List.filterMap identity
                [ when (optional field /= [])
                    ( Type.function [ Type.named [] (aliasPrefix field ++ "OptionalArguments") ] (Type.named [] (aliasPrefix field ++ "OptionalArguments"))
                    , Elm.Arg.var "fillInOptionals____"
                    )
                , when (required field /= [])
                    ( Type.named [] (aliasPrefix field ++ "RequiredArguments"), Elm.Arg.var "requiredArgs____" )
                , compositeScope context field.typeRef
                    |> Maybe.map (\composite -> ( SelectionSet.annotation_.selectionSet (Type.var "decodesTo") (scopeAnnotation composite), Elm.Arg.var "object____" ))
                ]

        returnType : Type.Annotation
        returnType =
            SelectionSet.annotation_.selectionSet (TypeAnnotation.value context field.typeRef) (scopeAnnotation scope)
    in
    function arguments (body context field)
        |> Elm.withType (functionType (List.map Tuple.first arguments) returnType)
        |> Elm.declaration (CamelCaseName.normalized field.name)
        |> withDocumentation (DocComment.fieldDocumentation field)
        |> Elm.expose


functionType : List Type.Annotation -> Type.Annotation -> Type.Annotation
functionType arguments returnType =
    case arguments of
        [] ->
            returnType

        _ ->
            Type.function arguments returnType


withDocumentation : Maybe String -> Elm.Declaration -> Elm.Declaration
withDocumentation documentation declaration =
    documentation
        |> Maybe.map (\text -> Elm.withDocumentation text declaration)
        |> Maybe.withDefault declaration


scopeAnnotation : ( List String, String ) -> Type.Annotation
scopeAnnotation ( moduleName, name ) =
    Type.named moduleName name


{-| A function of zero to three arguments: the body gets the expression of each
one, in order.
-}
function : List Argument -> (List Elm.Expression -> Elm.Expression) -> Elm.Expression
function arguments toBody =
    case List.map Tuple.second arguments of
        [ a ] ->
            Elm.fn a (\x -> toBody [ x ])

        [ a, b ] ->
            Elm.fn2 a b (\x y -> toBody [ x, y ])

        [ a, b, c ] ->
            Elm.fn3 a b c (\x y z -> toBody [ x, y, z ])

        _ ->
            toBody []


{-| The body of the function of a field. The optional arguments are filled in a
`let`, then turned into a list of `Argument`s.
-}
body : Context -> Type.Field -> List Elm.Expression -> Elm.Expression
body context field arguments =
    let
        ( fillInOptionals, afterOptionals ) =
            take (optional field /= []) arguments

        ( requiredArgs, afterRequired ) =
            take (required field /= []) afterOptionals

        object : Maybe Elm.Expression
        object =
            List.head afterRequired

        requiredList : Maybe Elm.Expression
        requiredList =
            requiredArgs
                |> Maybe.map
                    (\record ->
                        required field
                            |> List.map (\arg -> Elm.apply Argument.values_.required [ Elm.string (CamelCaseName.raw arg.name), Elm.get (CamelCaseName.normalized arg.name) record, Input.argumentEncoder context arg.typeRef ])
                            |> Elm.list
                    )

        selectionOf : Maybe Elm.Expression -> Elm.Expression
        selectionOf optionalArgs =
            fieldSelection context field object (argumentsList optionalArgs requiredList)
    in
    case fillInOptionals of
        Just fill ->
            Elm.Let.letIn (\_ optionalArgs -> selectionOf (Just optionalArgs))
                |> Elm.Let.value "filledInOptionals____" (Elm.apply fill [ absentOptionals field ])
                |> Elm.Let.value "optionalArgs____" (optionalArgsList context field)
                |> Elm.Let.toExpression

        Nothing ->
            selectionOf Nothing


{-| The first argument when there is one, and the others.
-}
take : Bool -> List a -> ( Maybe a, List a )
take present arguments =
    case ( present, arguments ) of
        ( True, first :: rest ) ->
            ( Just first, rest )

        _ ->
            ( Nothing, arguments )


absentOptionals : Type.Field -> Elm.Expression
absentOptionals field =
    optional field
        |> List.map (\arg -> ( CamelCaseName.normalized arg.name, OptionalArgument.make_.absent ))
        |> Elm.record


{-| The optional arguments that the user filled, as `Argument`s. It refers to
`filledInOptionals____`, the first value of the `let`.
-}
optionalArgsList : Context -> Type.Field -> Elm.Expression
optionalArgsList context field =
    optional field
        |> List.map
            (\arg ->
                Elm.apply Argument.values_.optional
                    [ Elm.string (CamelCaseName.raw arg.name)
                    , Elm.get (CamelCaseName.normalized arg.name) (Elm.val "filledInOptionals____")
                    , Input.argumentEncoder context (nonNullable arg.typeRef)
                    ]
            )
        |> Elm.list
        |> Elm.Op.pipe (Elm.apply (Elm.value { importFrom = [ "List" ], name = "filterMap", annotation = Nothing }) [ Elm.value { importFrom = [ "Basics" ], name = "identity", annotation = Nothing } ])


{-| The arguments of the field for the library: the optional ones, then the
required ones.
-}
argumentsList : Maybe Elm.Expression -> Maybe Elm.Expression -> Elm.Expression
argumentsList optionalArgs requiredList =
    case ( optionalArgs, requiredList ) of
        ( Just optionals, Just requireds ) ->
            Elm.Op.append optionals requireds

        ( Just optionals, Nothing ) ->
            optionals

        ( Nothing, Just requireds ) ->
            requireds

        ( Nothing, Nothing ) ->
            Elm.list []


fieldSelection : Context -> Type.Field -> Maybe Elm.Expression -> Elm.Expression -> Elm.Expression
fieldSelection context field object argumentList =
    case object of
        Just selectionInside ->
            Elm.apply (Elm.value { importFrom = [ "Graphql", "Internal", "Builder", "Object" ], name = "selectionForCompositeField", annotation = Nothing })
                [ Elm.string (CamelCaseName.raw field.name)
                , argumentList
                , selectionInside
                , Output.compositeDecoder context field.typeRef
                ]

        Nothing ->
            Elm.apply Object.values_.selectionForField
                [ Elm.string (typeName context field.typeRef)
                , Elm.string (CamelCaseName.raw field.name)
                , argumentList
                , Output.decoder context field.typeRef
                ]


{-| The name of the type of a scalar or enum field, which the library uses to
tell apart fields of the same name and different types, such as
`(Maybe (List Enum.Episode.Episode))`: the type of the field, without the base
module. The library hashes it into the alias of the field in the query, so it
stays as the generator always wrote it.
-}
typeName : Context -> TypeReference -> String
typeName context (TypeReference referrableType nullable) =
    let
        name : String
        name =
            case referrableType of
                Type.Scalar scalar ->
                    scalarTypeName context scalar

                Type.List typeRef ->
                    "(List " ++ typeName context typeRef ++ ")"

                Type.EnumRef enumName ->
                    GeneratedModule.enumTypeName { apiSubmodule = [] } enumName |> String.join "."

                _ ->
                    "decodesTo"
    in
    case nullable of
        Type.Nullable ->
            "(Maybe " ++ name ++ ")"

        Type.NonNullable ->
            name


scalarTypeName : Context -> Scalar.Scalar -> String
scalarTypeName context scalar =
    case scalar of
        Scalar.String ->
            "String"

        Scalar.Boolean ->
            "Bool"

        Scalar.Int ->
            "Int"

        Scalar.Float ->
            "Float"

        Scalar.Custom customScalarName ->
            context.scalarCodecsModule
                |> Maybe.map ModuleName.toList
                |> Maybe.withDefault [ "ScalarCodecs" ]
                |> (\moduleName -> moduleName ++ [ ClassCaseName.normalized customScalarName ])
                |> String.join "."


{-| The scope type of the object, interface or union at the bottom of a type,
when there is one.
-}
compositeScope : Context -> TypeReference -> Maybe ( List String, String )
compositeScope context (TypeReference referrableType _) =
    case referrableType of
        Type.ObjectRef name ->
            Just (GeneratedModule.scopeType (GeneratedModule.object context (ClassCaseName.build name)))

        Type.InterfaceRef name ->
            Just (GeneratedModule.scopeType (GeneratedModule.interface context (ClassCaseName.build name)))

        Type.UnionRef name ->
            Just (GeneratedModule.scopeType (GeneratedModule.union context (ClassCaseName.build name)))

        Type.List typeRef ->
            compositeScope context typeRef

        Type.Scalar _ ->
            Nothing

        Type.EnumRef _ ->
            Nothing

        Type.InputObjectRef _ ->
            MyDebug.crash "TODO"


when : Bool -> a -> Maybe a
when condition value =
    if condition then
        Just value

    else
        Nothing
