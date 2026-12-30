module Graphql.Generator.OneOfConstructor exposing (all, name)

{-| The names of the constructors for input objects with `@oneOf`.
-}

import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


{-| The constructor of a field, such as `ShapeInput_Circle` for the field `circle`
of `ShapeInput`. It starts with the input object because all the input objects
share a module, and two of them can have a field with the same name. Without the
underscore, `byId` of `Search` and `id` of `SearchBy` would both be `SearchById`.
-}
name : String -> Type.Field -> String
name typeName field =
    typeName ++ "_" ++ ClassCaseName.normalized (ClassCaseName.build (CamelCaseName.raw field.name))


{-| Every `@oneOf` constructor of a schema. `field` says where it comes from, as in
`by of SearchInput`.
-}
all : List TypeDefinition -> List { name : String, field : String }
all typeDefinitions =
    List.concatMap ofTypeDefinition typeDefinitions


ofTypeDefinition : TypeDefinition -> List { name : String, field : String }
ofTypeDefinition (TypeDefinition typeName definableType _) =
    case definableType of
        Type.OneOfInputObjectType fields ->
            List.map
                (\field ->
                    { name = name (ClassCaseName.normalized typeName) field
                    , field = CamelCaseName.raw field.name ++ " of " ++ ClassCaseName.raw typeName
                    }
                )
                fields

        _ ->
            []
