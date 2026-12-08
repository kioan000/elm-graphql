module Graphql.Generator.Interface exposing (generate)

{-| The module of an interface: its fragments, one for each type that implements
it, then the declarations of each of its fields, as for an object.
-}

import Dict
import Elm
import Graphql.Generator.Context exposing (Context)
import Graphql.Generator.Field as Field
import Graphql.Generator.Fragments as Fragments exposing (Fragment)
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Generator.ModuleName as GeneratedModule
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


generate : Context -> String -> List String -> List Type.Field -> String
generate context name moduleName fields =
    let
        scope : ( List String, String )
        scope =
            GeneratedModule.scopeType (GeneratedModule.interface context (ClassCaseName.build name))
    in
    [ [ Elm.docs ("The fragments and the fields of the interface `" ++ ClassCaseName.normalized (ClassCaseName.build name) ++ "`.")
      , Elm.docs "# Fragments"
      ]
    , context.interfaces
        |> Dict.get name
        |> Maybe.withDefault []
        |> List.filterMap (fragment context)
        |> Fragments.declarations
            { documentation = "Build an exhaustive selection of type-specific fragments."
            , scope = scope
            }
    , if List.isEmpty fields then
        []

      else
        Elm.docs "# Fields" :: List.concatMap (Field.forObject context scope) fields
    ]
        |> List.concat
        |> GeneratedImports.file moduleName imports


{-| A type that implements the interface: an object, or another interface.
-}
fragment : Context -> TypeDefinition -> Maybe Fragment
fragment context (TypeDefinition name definableType _) =
    case definableType of
        Type.ObjectType _ _ ->
            Just { name = name, scope = GeneratedModule.scopeType (GeneratedModule.object context name) }

        Type.InterfaceType _ _ ->
            Just { name = name, scope = GeneratedModule.scopeType (GeneratedModule.interface context name) }

        _ ->
            Nothing


imports : List GeneratedImports.Import
imports =
    [ GeneratedImports.builderArgument
    , GeneratedImports.builderObject
    , GeneratedImports.operation
    , GeneratedImports.selectionSet
    , GeneratedImports.optionalArgument
    , GeneratedImports.jsonDecode
    , GeneratedImports.internalEncode
    ]
