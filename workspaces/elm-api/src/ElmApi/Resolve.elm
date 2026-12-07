module ElmApi.Resolve exposing
    ( Context, context
    , typeName
    )

{-| Finds the module that a type name in a file comes from.

A name in a type annotation can be written in many ways: `Decoder`,
`Decode.Decoder` or `Json.Decode.Decoder`, depending on the imports of the file.
The resolved name is the same for all of them: the module that defines the type,
and its name.

@docs Context, context
@docs typeName

-}

import Dict exposing (Dict)
import Elm.Syntax.Declaration exposing (Declaration(..))
import Elm.Syntax.Exposing exposing (Exposing(..), TopLevelExpose(..))
import Elm.Syntax.File exposing (File)
import Elm.Syntax.Import exposing (Import)
import Elm.Syntax.Module as Module
import Elm.Syntax.ModuleName exposing (ModuleName)
import Elm.Syntax.Node as Node


{-| What a file knows about type names: its own types, and the modules and types
that its imports bring.
-}
type Context
    = Context
        { moduleName : ModuleName
        , localTypes : List String
        , moduleAliases : Dict String (List ModuleName)
        , exposedTypes : Dict String ModuleName
        }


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


{-| The context of a parsed file.
-}
context : File -> Context
context file =
    let
        imports : List Import
        imports =
            List.map Node.value file.imports

        aliasOf : Import -> ( String, ModuleName )
        aliasOf import_ =
            let
                name : ModuleName
                name =
                    Node.value import_.moduleName
            in
            ( String.join "." (Maybe.withDefault name (Maybe.map Node.value import_.moduleAlias)), name )
    in
    Context
        { moduleName = Module.moduleName (Node.value file.moduleDefinition)
        , localTypes = List.filterMap localType file.declarations
        , moduleAliases =
            (defaultModuleAliases ++ List.map aliasOf imports)
                |> List.foldl (\( alias, name ) -> Dict.update alias (Just << addUnique name << Maybe.withDefault [])) Dict.empty
        , exposedTypes = List.foldl addExposedTypes defaultTypes imports
        }


{-| A file can import the same module twice: the second import adds nothing.
-}
addUnique : ModuleName -> List ModuleName -> List ModuleName
addUnique name names =
    if List.member name names then
        names

    else
        name :: names


localType : Node.Node Declaration -> Maybe String
localType declaration =
    case Node.value declaration of
        AliasDeclaration { name } ->
            Just (Node.value name)

        CustomTypeDeclaration { name } ->
            Just (Node.value name)

        _ ->
            Nothing


addExposedTypes : Import -> Dict String ModuleName -> Dict String ModuleName
addExposedTypes import_ exposed =
    case Maybe.map Node.value import_.exposingList of
        Just (Explicit items) ->
            List.foldl
                (\item ->
                    case Node.value item of
                        TypeOrAliasExpose name ->
                            Dict.insert name (Node.value import_.moduleName)

                        TypeExpose { name } ->
                            Dict.insert name (Node.value import_.moduleName)

                        _ ->
                            identity
                )
                exposed
                items

        _ ->
            exposed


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
                case Dict.get name ctx.exposedTypes of
                    Just moduleName ->
                        Ok ( moduleName, name )

                    Nothing ->
                        Err ("The type " ++ name ++ " is not defined or imported by name.")

        _ ->
            case Dict.get (String.join "." qualifier) ctx.moduleAliases of
                Just [ moduleName ] ->
                    Ok ( moduleName, name )

                Just _ ->
                    Err ("The qualifier " ++ String.join "." qualifier ++ " names more than one module.")

                Nothing ->
                    Err ("The module " ++ String.join "." qualifier ++ " of " ++ name ++ " is not imported.")
