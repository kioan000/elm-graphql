module Graphql.Parser.Type exposing
    ( Arg
    , DefinableType(..)
    , EnumValue
    , Field
    , IsNullable(..)
    , RawTypeRef(..)
    , ReferrableType(..)
    , TypeDefinition(..)
    , TypeReference(..)
    , decoder
    , interfacesImplemented
    , isInterfaceType
    , isObjectType
    , parseRef
    , rawName
    , typeDefinition
    , typeRefDecoder
    )

import Graphql.Parser.CamelCaseName as CamelCaseName exposing (CamelCaseName)
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Scalar as Scalar exposing (Scalar)
import Graphql.Parser.TypeKind as TypeKind exposing (TypeKind)
import Json.Decode as Decode exposing (Decoder)
import Result.Extra


{-| The decoder of a type of the introspection result. With `oneOf`, an input
object whose `isOneOf` is true is a `OneOfInputObjectType`; without it, it is an
input object like the others, as before the option existed.
-}
decoder : { oneOf : Bool } -> Decoder TypeDefinition
decoder options =
    Decode.field "kind" Decode.string
        |> Decode.andThen (decodeKind options)


decodeKind : { oneOf : Bool } -> String -> Decoder TypeDefinition
decodeKind options kind =
    case kind of
        "OBJECT" ->
            objectDecoder

        "ENUM" ->
            enumDecoder

        "SCALAR" ->
            scalarDecoder

        "INTERFACE" ->
            interfaceDecoder

        "UNION" ->
            unionDecoder

        "INPUT_OBJECT" ->
            inputObjectDecoder options

        _ ->
            Decode.fail ("Unexpected kind " ++ kind)


scalarDecoder : Decoder TypeDefinition
scalarDecoder =
    Decode.map (\scalarName -> typeDefinition scalarName ScalarType Nothing)
        (Decode.field "name" Decode.string)


inputObjectDecoder : { oneOf : Bool } -> Decoder TypeDefinition
inputObjectDecoder options =
    Decode.map3 createInputObject
        (isOneOfDecoder |> Decode.map ((&&) options.oneOf))
        (Decode.field "name" Decode.string)
        (inputField
            |> Decode.andThen parseField
            |> Decode.list
            |> Decode.field "inputFields"
        )


interfaceDecoder : Decoder TypeDefinition
interfaceDecoder =
    Decode.map3 createInterface
        (Decode.field "name" Decode.string)
        (fieldDecoder
            |> Decode.andThen parseField
            |> Decode.list
            |> Decode.field "fields"
        )
        (Decode.field "interfaces" (Decode.maybe (Decode.string |> Decode.field "name" |> Decode.list))
            |> Decode.map (Maybe.map (List.map ClassCaseName.build))
            |> Decode.map (Maybe.withDefault [])
        )


unionDecoder : Decoder TypeDefinition
unionDecoder =
    Decode.map2 createUnion
        (Decode.field "name" Decode.string)
        (Decode.field "possibleTypes" (Decode.string |> Decode.field "name" |> Decode.list))


parseField : RawField -> Decoder Field
parseField { name, ofType, args, description } =
    let
        argRefs =
            args
                |> List.map
                    (\arg ->
                        parseRef arg.ofType
                            |> Result.map
                                (\argType ->
                                    { name = CamelCaseName.build arg.name
                                    , description = arg.description
                                    , typeRef = argType
                                    }
                                )
                    )
                |> Result.Extra.combine
    in
    case Result.map2 Tuple.pair (parseRef ofType) argRefs of
        Ok ( ofTypeRef, okArgRefs ) ->
            Decode.succeed
                { name = CamelCaseName.build name
                , description = description
                , typeRef = ofTypeRef
                , args = okArgRefs
                }

        Err error ->
            Decode.fail error


objectDecoder : Decoder TypeDefinition
objectDecoder =
    Decode.map3 createObject
        (Decode.field "name" Decode.string)
        (fieldDecoder
            |> Decode.andThen parseField
            |> Decode.list
            |> Decode.field "fields"
        )
        (Decode.field "interfaces" (Decode.maybe (Decode.string |> Decode.field "name" |> Decode.list))
            |> Decode.map (Maybe.map (List.map ClassCaseName.build))
            |> Decode.map (Maybe.withDefault [])
        )


enumDecoder : Decoder TypeDefinition
enumDecoder =
    Decode.map3 createEnum
        (Decode.field "name" Decode.string)
        (Decode.maybe (Decode.field "description" Decode.string))
        (enumValueDecoder
            |> Decode.list
            |> Decode.field "enumValues"
        )


enumValueDecoder : Decoder EnumValue
enumValueDecoder =
    Decode.map2 EnumValue
        (Decode.field "name" Decode.string |> Decode.map ClassCaseName.build)
        (Decode.field "description" (Decode.maybe Decode.string))


type alias EnumValue =
    { name : ClassCaseName
    , description : Maybe String
    }


createEnum : String -> Maybe String -> List EnumValue -> TypeDefinition
createEnum enumName description enumValues =
    typeDefinition enumName (EnumType enumValues) description


createObject : String -> List Field -> List ClassCaseName -> TypeDefinition
createObject objectName fields interfaces_ =
    typeDefinition objectName (ObjectType fields interfaces_) Nothing


createInterface : String -> List Field -> List ClassCaseName -> TypeDefinition
createInterface interfaceName fields interfaces_ =
    typeDefinition interfaceName (InterfaceType fields interfaces_) Nothing


{-| `isOneOf` of an input object. An introspection result from a server or a
query that does not know `@oneOf` has no such field, or `null`.
-}
isOneOfDecoder : Decoder Bool
isOneOfDecoder =
    Decode.maybe (Decode.field "isOneOf" (Decode.nullable Decode.bool))
        |> Decode.map (Maybe.andThen identity >> Maybe.withDefault False)


createInputObject : Bool -> String -> List Field -> TypeDefinition
createInputObject isOneOf inputObjectName fields =
    if isOneOf then
        typeDefinition inputObjectName (OneOfInputObjectType fields) Nothing

    else
        typeDefinition inputObjectName (InputObjectType fields) Nothing


createUnion : String -> List String -> TypeDefinition
createUnion interfaceName possibleTypes =
    typeDefinition interfaceName (UnionType (List.map ClassCaseName.build possibleTypes)) Nothing


typeRefDecoder : Decoder RawTypeRef
typeRefDecoder =
    Decode.map3 createRawTypeRef
        (Decode.field "name" Decode.string |> Decode.maybe)
        (Decode.field "kind" TypeKind.decoder)
        (Decode.maybe
            (Decode.field "ofType"
                (Decode.lazy (\_ -> typeRefDecoder))
            )
        )


fieldDecoder : Decoder RawField
fieldDecoder =
    Decode.map4 RawField
        (Decode.field "name" Decode.string)
        descriptionWithDeprecationDecoder
        (Decode.field "type" typeRefDecoder)
        (argDecoder |> Decode.list |> Decode.field "args")


inputField : Decoder RawField
inputField =
    Decode.map4 RawField
        (Decode.field "name" Decode.string)
        (Decode.field "description" (Decode.maybe Decode.string))
        (Decode.field "type" typeRefDecoder)
        (Decode.succeed [])


argDecoder : Decoder RawArg
argDecoder =
    Decode.map3 RawArg
        (Decode.field "name" Decode.string)
        (Decode.field "description" (Decode.maybe Decode.string))
        (Decode.field "type" typeRefDecoder)


descriptionWithDeprecationDecoder : Decoder (Maybe String)
descriptionWithDeprecationDecoder =
    Decode.map3
        (\description isDeprecated deprecationReason ->
            Maybe.map
                (\desc ->
                    if isDeprecated then
                        desc ++ "\n@deprecated " ++ Maybe.withDefault "" deprecationReason

                    else
                        desc
                )
                description
        )
        (Decode.field "description" (Decode.maybe Decode.string))
        (Decode.field "isDeprecated" Decode.bool)
        (Decode.field "deprecationReason" (Decode.maybe Decode.string))


createRawTypeRef : Maybe String -> TypeKind -> Maybe RawTypeRef -> RawTypeRef
createRawTypeRef stringMaybe typeKind rawTypeRefMaybe =
    RawTypeRef { name = stringMaybe, kind = typeKind, ofType = rawTypeRefMaybe }


type alias Arg =
    { name : CamelCaseName
    , description : Maybe String
    , typeRef : TypeReference
    }


type alias Field =
    { name : CamelCaseName
    , description : Maybe String
    , typeRef : TypeReference
    , args : List Arg
    }


type TypeDefinition
    = TypeDefinition ClassCaseName DefinableType (Maybe String)


typeDefinition : String -> DefinableType -> Maybe String -> TypeDefinition
typeDefinition name definableType_ description =
    TypeDefinition (ClassCaseName.build name) definableType_ description


type DefinableType
    = ScalarType
    | ObjectType (List Field) (List ClassCaseName)
    | InterfaceType (List Field) (List ClassCaseName)
    | UnionType (List ClassCaseName)
    | EnumType (List EnumValue)
    | InputObjectType (List Field)
      -- An input object of `@oneOf`, when the option `--one-of` is on: exactly
      -- one of its fields is set.
    | OneOfInputObjectType (List Field)


type TypeReference
    = TypeReference ReferrableType IsNullable


type ReferrableType
    = Scalar Scalar
    | List TypeReference
    | EnumRef ClassCaseName
    | ObjectRef String
    | InputObjectRef ClassCaseName
    | UnionRef String
    | InterfaceRef String


isObjectType : TypeDefinition -> Bool
isObjectType typeDef =
    case typeDef of
        TypeDefinition _ (ObjectType _ _) _ ->
            True

        _ ->
            False


isInterfaceType : TypeDefinition -> Bool
isInterfaceType typeDef =
    case typeDef of
        TypeDefinition _ (InterfaceType _ _) _ ->
            True

        _ ->
            False


{-| Returns a list of ClassCaseName of the Interfaces that this Type
implements
-}
interfacesImplemented : TypeDefinition -> List ClassCaseName
interfacesImplemented typeDef =
    case typeDef of
        TypeDefinition _ (InterfaceType _ i) _ ->
            i

        TypeDefinition _ (ObjectType _ i) _ ->
            i

        _ ->
            []


rawName : TypeDefinition -> String
rawName (TypeDefinition n _ _) =
    ClassCaseName.raw n


parseRef : RawTypeRef -> Result String TypeReference
parseRef =
    parseWith Nullable


{-| A type reference, nullable unless it is inside a NON\_NULL reference.
-}
parseWith : IsNullable -> RawTypeRef -> Result String TypeReference
parseWith nullability (RawTypeRef rawTypeRef) =
    let
        named : (String -> ReferrableType) -> String -> Result String TypeReference
        named toReference missingName =
            case rawTypeRef.name of
                Just name ->
                    Ok (TypeReference (toReference name) nullability)

                Nothing ->
                    Err (missingNameError nullability missingName)
    in
    case rawTypeRef.kind of
        TypeKind.NonNull ->
            parseNonNull nullability rawTypeRef.ofType

        TypeKind.List ->
            case rawTypeRef.ofType of
                Just nestedOfType ->
                    parseRef nestedOfType
                        |> Result.map (\listRef -> TypeReference (List listRef) nullability)

                Nothing ->
                    Err (missingListTypeError nullability)

        TypeKind.Scalar ->
            named (Scalar.parse >> Scalar) "Should not get null names for scalar references"

        TypeKind.Interface ->
            named InterfaceRef "Should not get null names for interface references"

        TypeKind.Object ->
            named ObjectRef "Should not get null names for object references"

        TypeKind.Enum ->
            named (ClassCaseName.build >> EnumRef) "Should not get null names for enum references"

        TypeKind.InputObject ->
            named (ClassCaseName.build >> InputObjectRef) "Should not get null names for input object references"

        TypeKind.Union ->
            named UnionRef "Expected string but got Nothing"


{-| A NON\_NULL reference makes the type it wraps non-nullable. Without a wrapped
type, it reads as a nullable String.
-}
parseNonNull : IsNullable -> Maybe RawTypeRef -> Result String TypeReference
parseNonNull nullability ofType =
    case ( nullability, ofType ) of
        ( NonNullable, _ ) ->
            Err "Can't have nested non-null types"

        ( Nullable, Just wrapped ) ->
            parseWith NonNullable wrapped

        ( Nullable, Nothing ) ->
            Ok ignoreRef


{-| The error of a named reference without a name. A nullable one names its kind.
-}
missingNameError : IsNullable -> String -> String
missingNameError nullability nullableError =
    case nullability of
        Nullable ->
            nullableError

        NonNullable ->
            "Expected string but got Nothing"


missingListTypeError : IsNullable -> String
missingListTypeError nullability =
    case nullability of
        Nullable ->
            "Missing nested type for List reference"

        NonNullable ->
            ""


ignoreRef : TypeReference
ignoreRef =
    TypeReference (Scalar Scalar.String) Nullable


type IsNullable
    = Nullable
    | NonNullable


type RawTypeRef
    = RawTypeRef
        { name : Maybe String
        , kind : TypeKind
        , ofType : Maybe RawTypeRef
        }


type alias RawField =
    { name : String
    , description : Maybe String
    , ofType : RawTypeRef
    , args : List RawArg
    }


type alias RawArg =
    { name : String
    , description : Maybe String
    , ofType : RawTypeRef
    }
