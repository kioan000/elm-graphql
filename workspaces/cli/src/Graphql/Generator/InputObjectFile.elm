module Graphql.Generator.InputObjectFile exposing (generate)

{-| The module InputObject under the base module. For each input object of the
schema: its type, a function that builds it from its required fields and the
optional ones the user fills, and its encoder. An input object that refers to
itself, directly or through others, is a custom type that wraps a record,
since a type alias cannot refer to itself. With no input object, the module
has a placeholder.

An input object of `@oneOf` is a custom type instead, with a constructor for
each field, so that exactly one of them is set; with `--one-of-as-records`, it
is a record like the others.

-}

import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Case
import Elm.Let
import Gen.Graphql.Internal.Encode as Encode
import Gen.Graphql.OptionalArgument as OptionalArgument
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.DocComment as DocComment
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Generator.Input as Input
import Graphql.Generator.InputObjectLoops as InputObjectLoops
import Graphql.Generator.OneOfConstructor as OneOfConstructor
import Graphql.Generator.TypeAnnotation as TypeAnnotation
import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


generate : Context -> List TypeDefinition -> ( List String, String )
generate context typeDefinitions =
    let
        moduleName : List String
        moduleName =
            context.apiSubmodule ++ [ "InputObject" ]
    in
    ( moduleName
    , typeDefinitions
        |> List.filterMap (inputObject (List.map .name (OneOfConstructor.all typeDefinitions)) typeDefinitions)
        |> declarations context
        |> GeneratedImports.file moduleName
            [ GeneratedImports.builderArgument
            , GeneratedImports.builderObject
            , GeneratedImports.selectionSet
            , GeneratedImports.optionalArgument
            , GeneratedImports.internalEncode
            ]
    )


{-| An input object of the schema. Only one that is a record can have a loop:
the custom type of one of `@oneOf` can refer to itself.
-}
type InputObject
    = Record RecordObject
    | OneOf OneOfObject


{-| `wrapper` is the constructor around the record, when the input object refers
to itself. `oneOfConstructors` lists the `@oneOf` constructors of the module: the
record must not become a constructor with one of those names.
-}
type alias RecordObject =
    { name : String
    , fields : List Type.Field
    , hasLoop : Bool
    , wrapper : String
    , oneOfConstructors : List String
    }


type alias OneOfObject =
    { name : String
    , fields : List Type.Field
    }


inputObject : List String -> List TypeDefinition -> TypeDefinition -> Maybe InputObject
inputObject oneOfConstructors typeDefinitions ((TypeDefinition name definableType _) as typeDefinition) =
    case definableType of
        Type.InputObjectType fields ->
            Record
                { name = ClassCaseName.normalized name
                , fields = fields
                , hasLoop = InputObjectLoops.hasLoop typeDefinitions typeDefinition
                , wrapper = wrapperName oneOfConstructors typeDefinitions (ClassCaseName.normalized name)
                , oneOfConstructors = oneOfConstructors
                }
                |> Just

        Type.OneOfInputObjectType fields ->
            OneOf { name = ClassCaseName.normalized name, fields = fields }
                |> Just

        _ ->
            Nothing


{-| The constructor around the record of an input object that refers to itself. It
has the name of the input object. If a `@oneOf` constructor already has that
name, add an underscore, as for the reserved words of Elm. The type keeps its
name.
-}
wrapperName : List String -> List TypeDefinition -> String -> String
wrapperName oneOfConstructors typeDefinitions name =
    if List.member name oneOfConstructors then
        freeName (oneOfConstructors ++ List.map (\(TypeDefinition typeName _ _) -> ClassCaseName.normalized typeName) typeDefinitions) (name ++ "_")

    else
        name


freeName : List String -> String -> String
freeName taken name =
    if List.member name taken then
        freeName taken (name ++ "_")

    else
        name


declarations : Context -> List InputObject -> List Elm.Declaration
declarations context inputObjects =
    case inputObjects of
        [] ->
            [ placeholder ]

        _ ->
            List.concatMap (inputObjectDeclarations context) inputObjects ++ identityAlias inputObjects


inputObjectDeclarations : Context -> InputObject -> List Elm.Declaration
inputObjectDeclarations context inputObject_ =
    case inputObject_ of
        Record object ->
            recordDeclarations context object

        OneOf object ->
            [ Elm.docs ("# " ++ object.name)
            , Elm.group [ oneOfType context object, oneOfEncode context object ]
            ]


recordDeclarations : Context -> RecordObject -> List Elm.Declaration
recordDeclarations context object =
    [ Elm.docs ("# " ++ object.name)
    , [ inputObjectType context object
      , [ build object ]
      , fieldsAlias context object (object.name ++ "RequiredFields") (requiredFields object)
      , fieldsAlias context object (object.name ++ "OptionalFields") (optionalFields object)
      , [ encode context object ]
      ]
        |> List.concat
        |> Elm.group
    ]


isNullable : Type.Field -> Bool
isNullable field =
    case field.typeRef of
        Type.TypeReference _ nullable ->
            nullable == Type.Nullable


requiredFields : RecordObject -> List Type.Field
requiredFields object =
    List.filter (isNullable >> not) object.fields


optionalFields : RecordObject -> List Type.Field
optionalFields object =
    List.filter isNullable object.fields


fieldName : Type.Field -> String
fieldName field =
    CamelCaseName.normalized field.name


{-| The record type of some fields of an input object.
-}
fieldsRecord : Context -> List Type.Field -> Type.Annotation
fieldsRecord context fields =
    fields
        |> List.map (\field -> ( fieldName field, TypeAnnotation.inputObjectField context field.typeRef ))
        |> Type.record


{-| `XRequiredFields` or `XOptionalFields`, when there are such fields.
-}
fieldsAlias : Context -> RecordObject -> String -> List Type.Field -> List Elm.Declaration
fieldsAlias context object aliasName fields =
    case fields of
        [] ->
            []

        _ ->
            [ fieldsRecord context fields |> recordAlias object aliasName |> Elm.expose ]


inputObjectType : Context -> RecordObject -> List Elm.Declaration
inputObjectType context object =
    if object.hasLoop then
        [ fieldsRecord context object.fields
            |> recordAlias object (object.name ++ "Raw")
            |> Elm.withDocumentation (rawDocumentation object.name)
            |> Elm.expose
        , Elm.customType object.name [ Elm.variantWith object.wrapper [ Type.named [] (object.name ++ "Raw") ] ]
            |> Elm.withDocumentation ("Type for the " ++ object.name ++ " input object.")
            |> Elm.exposeConstructor
        ]

    else
        [ fieldsRecord context object.fields
            |> recordAlias object object.name
            |> Elm.withDocumentation ("Type for the " ++ object.name ++ " input object.")
            |> Elm.expose
        ]


{-| In Elm, the type alias of a record also defines a constructor. An input object
called `SearchInput_Box` would then clash with the constructor of the field `box`
of `SearchInput`. An alias of another alias defines no constructor, so a record
with such a name goes through `Record____`. Other records do not need it, and
people may use their constructors.
-}
recordAlias : RecordObject -> String -> Type.Annotation -> Elm.Declaration
recordAlias object aliasName record =
    if List.member aliasName object.oneOfConstructors then
        Elm.alias aliasName (Type.namedWith [] identityAliasName [ record ])

    else
        Elm.alias aliasName record


identityAliasName : String
identityAliasName =
    "Record____"


{-| Declares `Record____` if a record uses it. The module does not expose it.
-}
identityAlias : List InputObject -> List Elm.Declaration
identityAlias inputObjects =
    if List.any needsIdentityAlias inputObjects then
        [ Elm.alias identityAliasName (Type.var "fields")
            |> Elm.withDocumentation "A record type alias that goes through this one does not define a constructor,\nso its name can also be the name of a `@oneOf` constructor."
        ]

    else
        []


needsIdentityAlias : InputObject -> Bool
needsIdentityAlias inputObject_ =
    case inputObject_ of
        Record object ->
            List.any (\aliasName -> List.member aliasName object.oneOfConstructors) (aliasNames object)

        OneOf _ ->
            False


{-| The names of the record type aliases that an input object needs.
-}
aliasNames : RecordObject -> List String
aliasNames object =
    [ ( True
      , if object.hasLoop then
            object.name ++ "Raw"

        else
            object.name
      )
    , ( requiredFields object /= [], object.name ++ "RequiredFields" )
    , ( optionalFields object /= [], object.name ++ "OptionalFields" )
    ]
        |> List.filter Tuple.first
        |> List.map Tuple.second


rawDocumentation : String -> String
rawDocumentation name =
    "Type alias for the `"
        ++ name
        ++ "` attributes. Note that this type\nneeds to use the `"
        ++ name
        ++ "` type (not just a plain type alias) because it has\nreferences to itself either directly (recursive) or indirectly (circular). See\n<https://github.com/dillonkearns/elm-graphql/issues/33>."


{-| `buildX`: the input object, from its required fields, and a function that
fills the optional ones, which start `Absent`.
-}
build : RecordObject -> Elm.Declaration
build object =
    let
        required : Maybe ( Type.Annotation, Elm.Arg Elm.Expression )
        required =
            when (requiredFields object /= [])
                ( Type.named [] (object.name ++ "RequiredFields"), Elm.Arg.var "required____" )

        fillOptionals : Maybe ( Type.Annotation, Elm.Arg Elm.Expression )
        fillOptionals =
            when (optionalFields object /= [])
                ( Type.function [ Type.named [] (object.name ++ "OptionalFields") ] (Type.named [] (object.name ++ "OptionalFields"))
                , Elm.Arg.var "fillOptionals____"
                )

        arguments : List ( Type.Annotation, Elm.Arg Elm.Expression )
        arguments =
            List.filterMap identity [ required, fillOptionals ]
    in
    function arguments (buildBody object (required /= Nothing))
        |> Elm.withType (Type.function (List.map Tuple.first arguments) (Type.named [] object.name) |> withoutArguments arguments object.name)
        |> Elm.declaration ("build" ++ object.name)
        |> Elm.expose


{-| A function with no argument is its value.
-}
withoutArguments : List a -> String -> Type.Annotation -> Type.Annotation
withoutArguments arguments name annotation =
    case arguments of
        [] ->
            Type.named [] name

        _ ->
            annotation


{-| A function of the given arguments, zero to two: the body gets the
expression of each one, in order.
-}
function : List ( Type.Annotation, Elm.Arg Elm.Expression ) -> (List Elm.Expression -> Elm.Expression) -> Elm.Expression
function arguments body =
    case arguments of
        [ ( _, first ) ] ->
            Elm.fn first (\a -> body [ a ])

        [ ( _, first ), ( _, second ) ] ->
            Elm.fn2 first second (\a b -> body [ a, b ])

        _ ->
            body []


{-| The body of `buildX`: the record of all the fields, each from the required
ones or from the filled optional ones.
-}
buildBody : RecordObject -> Bool -> List Elm.Expression -> Elm.Expression
buildBody object hasRequired arguments =
    let
        required : Maybe Elm.Expression
        required =
            if hasRequired then
                List.head arguments

            else
                Nothing

        fillOptionals : Maybe Elm.Expression
        fillOptionals =
            if optionalFields object == [] then
                Nothing

            else
                List.head (List.reverse arguments)

        record : Maybe Elm.Expression -> Elm.Expression
        record optionals =
            object.fields
                |> List.map (\field -> ( fieldName field, fieldValue required optionals field ))
                |> Elm.record
                |> wrapInLoop object
    in
    case fillOptionals of
        Just fill ->
            Elm.Let.letIn (\optionals -> record (Just optionals))
                |> Elm.Let.value "optionals____" (Elm.apply fill [ absentOptionals object ])
                |> Elm.Let.toExpression

        Nothing ->
            record Nothing


fieldValue : Maybe Elm.Expression -> Maybe Elm.Expression -> Type.Field -> Elm.Expression
fieldValue required optionals field =
    (if isNullable field then
        optionals

     else
        required
    )
        |> Maybe.map (Elm.get (fieldName field))
        |> Maybe.withDefault Elm.unit


{-| The optional fields, all `Absent`.
-}
absentOptionals : RecordObject -> Elm.Expression
absentOptionals object =
    optionalFields object
        |> List.map (\field -> ( fieldName field, OptionalArgument.make_.absent ))
        |> Elm.record


wrapInLoop : RecordObject -> Elm.Expression -> Elm.Expression
wrapInLoop object record =
    if object.hasLoop then
        Elm.apply (Elm.val object.wrapper) [ record ]

    else
        record


{-| `encodeX`: the input object as an argument, an object with a field for each
field that has a value.
-}
encode : Context -> RecordObject -> Elm.Declaration
encode context object =
    Elm.fn (inputArgument object)
        (\input ->
            object.fields
                |> List.map (\field -> Elm.tuple (Elm.string (CamelCaseName.raw field.name)) (fieldEncoder context input field))
                |> Encode.maybeObject
        )
        |> Elm.withType (Type.function [ Type.named [] object.name ] Encode.annotation_.value)
        |> Elm.declaration ("encode" ++ object.name)
        |> Elm.withDocumentation ("Encode a " ++ object.name ++ " into a value that can be used as an argument.")
        |> Elm.expose


inputArgument : RecordObject -> Elm.Arg Elm.Expression
inputArgument object =
    if object.hasLoop then
        Elm.Arg.customType object.wrapper identity
            |> Elm.Arg.item (Elm.Arg.var "input____")

    else
        Elm.Arg.var "input____"


{-| A required field is always `Just` its encoded value; an optional one only
when it is not `Absent`.
-}
fieldEncoder : Context -> Elm.Expression -> Type.Field -> Elm.Expression
fieldEncoder context input field =
    case field.typeRef of
        Type.TypeReference referrableType Type.NonNullable ->
            Elm.apply (Input.encoder context referrableType) [ Elm.get (fieldName field) input ]
                |> Elm.just

        Type.TypeReference referrableType Type.Nullable ->
            Elm.apply Encode.values_.optional [ Elm.get (fieldName field) input, Input.encoder context referrableType ]


{-| The type of an input object of `@oneOf`: a constructor for each field, with
its value. The value is never null: GraphQL requires the one field that is set
to have a value.
-}
oneOfType : Context -> OneOfObject -> Elm.Declaration
oneOfType context object =
    object.fields
        |> List.map
            (\field ->
                Elm.variantWith (OneOfConstructor.name object.name field)
                    [ TypeAnnotation.inputObjectField context (nonNullable field.typeRef) ]
            )
        |> Elm.customType object.name
        |> Elm.withDocumentation (oneOfDocumentation object)
        |> Elm.exposeConstructor


{-| The documentation of the type of an input object of `@oneOf`, with the
description of each field after its constructor.
-}
oneOfDocumentation : OneOfObject -> String
oneOfDocumentation object =
    object.fields
        |> List.map (\field -> { constructor = OneOfConstructor.name object.name field, description = field.description })
        |> DocComment.oneOfDocumentation
            ("Type for the "
                ++ object.name
                ++ " input object, of `@oneOf`:\nexactly one of its fields is set, the one of the constructor."
            )


nonNullable : Type.TypeReference -> Type.TypeReference
nonNullable (Type.TypeReference referrableType _) =
    Type.TypeReference referrableType Type.NonNullable


{-| `encodeX` of an input object of `@oneOf`: an object with the one field that
is set.
-}
oneOfEncode : Context -> OneOfObject -> Elm.Declaration
oneOfEncode context object =
    Elm.fn (Elm.Arg.var "input____")
        (\input ->
            object.fields
                |> List.map (oneOfBranch context object)
                |> Elm.Case.custom input (Type.named [] object.name)
        )
        |> Elm.withType (Type.function [ Type.named [] object.name ] Encode.annotation_.value)
        |> Elm.declaration ("encode" ++ object.name)
        |> Elm.withDocumentation ("Encode a " ++ object.name ++ " into a value that can be used as an argument.")
        |> Elm.expose


oneOfBranch : Context -> OneOfObject -> Type.Field -> Elm.Case.Branch
oneOfBranch context object field =
    case field.typeRef of
        Type.TypeReference referrableType _ ->
            Elm.Case.branch
                (Elm.Arg.customType (OneOfConstructor.name object.name field) identity
                    |> Elm.Arg.item (Elm.Arg.var "value____")
                )
                (\value ->
                    Encode.object
                        [ Elm.tuple (Elm.string (CamelCaseName.raw field.name))
                            (Elm.apply (Input.encoder context referrableType) [ value ])
                        ]
                )


placeholder : Elm.Declaration
placeholder =
    Elm.string ""
        |> Elm.withType Type.string
        |> Elm.declaration "placeholder"
        |> Elm.expose


when : Bool -> a -> Maybe a
when condition value =
    if condition then
        Just value

    else
        Nothing
