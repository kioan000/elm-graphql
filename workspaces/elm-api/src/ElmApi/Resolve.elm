module ElmApi.Resolve exposing
    ( Context, context
    , KnownTypes
    , typeName, valueName
    )

{-| Finds the module that a name in a file comes from.

A name can be written in many ways: `Decoder`, `Decode.Decoder` or
`Json.Decode.Decoder`, depending on the imports of the file. The resolved name is
the same for all of them: the module that defines it, and its name.

@docs Context, context
@docs KnownTypes
@docs typeName, valueName

-}

import Dict exposing (Dict)
import Elm.Syntax.Declaration exposing (Declaration(..))
import Elm.Syntax.Exposing exposing (Exposing(..), TopLevelExpose(..))
import Elm.Syntax.File exposing (File)
import Elm.Syntax.Import exposing (Import)
import Elm.Syntax.Module as Module
import Elm.Syntax.ModuleName exposing (ModuleName)
import Elm.Syntax.Node as Node exposing (Node)


{-| What a file knows about names: its own declarations, and the modules and
names that its imports bring.
-}
type Context
    = Context
        { moduleName : ModuleName
        , localTypes : List String
        , localValues : List String
        , moduleAliases : Dict String (List ModuleName)
        , exposedTypes : Dict String ModuleName
        , exposedValues : Dict String ModuleName
        }


{-| The constructors of custom types defined in other modules, by module and
type. A file that imports `Maybe exposing (Maybe(..))` can write `Just`, and only
the module of `Maybe` says that `Just` is one of its constructors.
-}
type alias KnownTypes =
    List ( ModuleName, List ( String, List String ) )


{-| The custom types of elm/core that every module can use without an import.
-}
coreTypes : KnownTypes
coreTypes =
    [ ( [ "Basics" ], [ ( "Bool", [ "True", "False" ] ), ( "Order", [ "LT", "EQ", "GT" ] ) ] )
    , ( [ "Maybe" ], [ ( "Maybe", [ "Just", "Nothing" ] ) ] )
    , ( [ "Result" ], [ ( "Result", [ "Ok", "Err" ] ) ] )
    ]


{-| The types that every Elm module can use without an import, and the module
that defines each one.
-}
defaultTypes : Dict String ModuleName
defaultTypes =
    Dict.fromList
        [ ( "Int", [ "Basics" ] )
        , ( "Float", [ "Basics" ] )
        , ( "Bool", [ "Basics" ] )
        , ( "Order", [ "Basics" ] )
        , ( "Never", [ "Basics" ] )
        , ( "List", [ "List" ] )
        , ( "Maybe", [ "Maybe" ] )
        , ( "Result", [ "Result" ] )
        , ( "String", [ "String" ] )
        , ( "Char", [ "Char" ] )
        , ( "Program", [ "Platform" ] )
        , ( "Cmd", [ "Platform", "Cmd" ] )
        , ( "Sub", [ "Platform", "Sub" ] )
        ]


{-| The values that every Elm module can use without an import: everything of
Basics, and the constructors of Maybe and Result.
-}
defaultValues : Dict String ModuleName
defaultValues =
    List.map (\name -> ( name, [ "Basics" ] )) basicsValues
        ++ List.map (\name -> ( name, [ "Basics" ] )) [ "True", "False", "LT", "EQ", "GT" ]
        ++ [ ( "Just", [ "Maybe" ] ), ( "Nothing", [ "Maybe" ] ), ( "Ok", [ "Result" ] ), ( "Err", [ "Result" ] ) ]
        |> Dict.fromList


basicsValues : List String
basicsValues =
    [ "toFloat", "round", "floor", "ceiling", "truncate", "max", "min", "compare", "not", "xor" ]
        ++ [ "modBy", "remainderBy", "negate", "abs", "clamp", "sqrt", "logBase", "e", "pi" ]
        ++ [ "cos", "sin", "tan", "acos", "asin", "atan", "atan2", "degrees", "radians", "turns" ]
        ++ [ "toPolar", "fromPolar", "isNaN", "isInfinite", "identity", "always", "never" ]


{-| The modules that every Elm module imports by default, and the names they
can be written with.
-}
defaultModuleAliases : List ( String, ModuleName )
defaultModuleAliases =
    [ ( "Basics", [ "Basics" ] )
    , ( "List", [ "List" ] )
    , ( "Maybe", [ "Maybe" ] )
    , ( "Result", [ "Result" ] )
    , ( "String", [ "String" ] )
    , ( "Char", [ "Char" ] )
    , ( "Tuple", [ "Tuple" ] )
    , ( "Debug", [ "Debug" ] )
    , ( "Platform", [ "Platform" ] )
    , ( "Cmd", [ "Platform", "Cmd" ] )
    , ( "Sub", [ "Platform", "Sub" ] )
    ]


{-| The context of a parsed file, with the custom types of other modules that it
may import with their constructors.
-}
context : KnownTypes -> File -> Context
context knownTypes file =
    let
        imports : List Import
        imports =
            List.map Node.value file.imports
    in
    Context
        { moduleName = Module.moduleName (Node.value file.moduleDefinition)
        , localTypes = List.filterMap localType file.declarations
        , localValues = List.concatMap localValues file.declarations
        , moduleAliases =
            (defaultModuleAliases ++ List.map aliasOf imports)
                |> List.foldl (\( alias, name ) -> Dict.update alias (Just << addUnique name << Maybe.withDefault [])) Dict.empty
        , exposedTypes = List.foldl addExposedTypes defaultTypes imports
        , exposedValues = List.foldl (addExposedValues (coreTypes ++ knownTypes)) defaultValues imports
        }


aliasOf : Import -> ( String, ModuleName )
aliasOf import_ =
    let
        name : ModuleName
        name =
            Node.value import_.moduleName
    in
    ( String.join "." (Maybe.withDefault name (Maybe.map Node.value import_.moduleAlias)), name )


{-| A file can import the same module twice: the second import adds nothing.
-}
addUnique : ModuleName -> List ModuleName -> List ModuleName
addUnique name names =
    if List.member name names then
        names

    else
        name :: names


localType : Node Declaration -> Maybe String
localType declaration =
    case Node.value declaration of
        AliasDeclaration { name } ->
            Just (Node.value name)

        CustomTypeDeclaration { name } ->
            Just (Node.value name)

        _ ->
            Nothing


{-| The values that a declaration defines: a function, a port, or the
constructors of a custom type. A record type alias defines a constructor too.
-}
localValues : Node Declaration -> List String
localValues declaration =
    case Node.value declaration of
        FunctionDeclaration function ->
            [ Node.value (Node.value function.declaration).name ]

        CustomTypeDeclaration { constructors } ->
            List.map (Node.value >> .name >> Node.value) constructors

        AliasDeclaration { name } ->
            [ Node.value name ]

        PortDeclaration { name } ->
            [ Node.value name ]

        _ ->
            []


exposedItems : Import -> List TopLevelExpose
exposedItems import_ =
    case Maybe.map Node.value import_.exposingList of
        Just (Explicit items) ->
            List.map Node.value items

        _ ->
            []


addExposedTypes : Import -> Dict String ModuleName -> Dict String ModuleName
addExposedTypes import_ exposed =
    List.foldl
        (\item ->
            case item of
                TypeOrAliasExpose name ->
                    Dict.insert name (Node.value import_.moduleName)

                TypeExpose { name } ->
                    Dict.insert name (Node.value import_.moduleName)

                _ ->
                    identity
        )
        exposed
        (exposedItems import_)


addExposedValues : KnownTypes -> Import -> Dict String ModuleName -> Dict String ModuleName
addExposedValues knownTypes import_ exposed =
    let
        from : ModuleName
        from =
            Node.value import_.moduleName
    in
    exposedItems import_
        |> List.concatMap (exposedValueNames knownTypes from)
        |> List.foldl (\name -> Dict.insert name from) exposed


{-| The values that one item of an `exposing` list brings: a function, or the
constructors of a known custom type exposed with `(..)`.
-}
exposedValueNames : KnownTypes -> ModuleName -> TopLevelExpose -> List String
exposedValueNames knownTypes from item =
    case item of
        FunctionExpose name ->
            [ name ]

        TypeExpose { name, open } ->
            Maybe.map (\_ -> constructorsOf knownTypes from name) open
                |> Maybe.withDefault []

        _ ->
            []


constructorsOf : KnownTypes -> ModuleName -> String -> List String
constructorsOf knownTypes from name =
    knownTypes
        |> List.filter (Tuple.first >> (==) from)
        |> List.concatMap Tuple.second
        |> List.filter (Tuple.first >> (==) name)
        |> List.concatMap Tuple.second


{-| The module that defines a type, from the way the file writes it: a module
qualifier, possibly empty, and a name. Fails when the file cannot see the type,
for instance when it comes from an import with `exposing (..)`, which only the
other module could explain.
-}
typeName : Context -> ( ModuleName, String ) -> Result String ( ModuleName, String )
typeName (Context ctx) ( qualifier, name ) =
    case qualifier of
        [] ->
            if List.member name ctx.localTypes then
                Ok ( ctx.moduleName, name )

            else
                Dict.get name ctx.exposedTypes
                    |> Maybe.map (\from -> ( from, name ))
                    |> Result.fromMaybe ("The type " ++ name ++ " is not defined or imported by name.")

        _ ->
            moduleName (Context ctx) qualifier
                |> Result.map (\from -> ( from, name ))


{-| The module that defines a value or a constructor, from the way the file
writes it. Fails like `typeName`. A local variable, such as an argument, is not
a value of a module: tell it apart before calling this.
-}
valueName : Context -> ( ModuleName, String ) -> Result String ( ModuleName, String )
valueName (Context ctx) ( qualifier, name ) =
    case qualifier of
        [] ->
            if List.member name ctx.localValues then
                Ok ( ctx.moduleName, name )

            else
                Dict.get name ctx.exposedValues
                    |> Maybe.map (\from -> ( from, name ))
                    |> Result.fromMaybe ("The value " ++ name ++ " is not defined or imported by name.")

        _ ->
            moduleName (Context ctx) qualifier
                |> Result.map (\from -> ( from, name ))


{-| The module that a qualifier names: `Decode` for `import Json.Decode as
Decode`, for instance.
-}
moduleName : Context -> ModuleName -> Result String ModuleName
moduleName (Context ctx) qualifier =
    case Dict.get (String.join "." qualifier) ctx.moduleAliases of
        Just [ name ] ->
            Ok name

        Just _ ->
            Err ("The qualifier " ++ String.join "." qualifier ++ " names more than one module.")

        Nothing ->
            Err ("The module " ++ String.join "." qualifier ++ " is not imported.")
