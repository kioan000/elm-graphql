module Graphql.Generator.OneOfConstructor exposing (all, name)

{-| The constructors of the custom types of `@oneOf`.
-}

import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type as Type exposing (TypeDefinition(..))


{-| The constructor of a field of an input object of `@oneOf`: the name of the
input object, an underscore, then the name of the field, such as
`ShapeInput_Circle`. All the input objects are in the same module, so the name of
the field alone could be the constructor of another one. The underscore keeps
`byId` of `Search` apart from `id` of `SearchBy`.
-}
name : String -> Type.Field -> String
name typeName field =
    typeName ++ "_" ++ ClassCaseName.normalized (ClassCaseName.build (CamelCaseName.raw field.name))


{-| All the constructors of the custom types of `@oneOf` of a schema, each with
its field, such as `by of SearchInput`.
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
