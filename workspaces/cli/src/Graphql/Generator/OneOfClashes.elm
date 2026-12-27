module Graphql.Generator.OneOfClashes exposing (Clash, find, message)

{-| The fields of `@oneOf` input objects that would have the same constructor,
which would not compile. The schema needs an input object whose name continues
another one after an underscore, such as `Search_By` with a field `id` next to
`Search` with a field `By_Id`: both would be `Search_By_Id`.
-}

import Dict exposing (Dict)
import Graphql.Generator.OneOfConstructor as OneOfConstructor
import Graphql.Parser.Type exposing (TypeDefinition)


{-| A constructor, and its fields.
-}
type alias Clash =
    { name : String
    , fields : List String
    }


{-| The constructors that more than one field would have.
-}
find : List TypeDefinition -> List Clash
find typeDefinitions =
    OneOfConstructor.all typeDefinitions
        |> List.foldr addField Dict.empty
        |> Dict.toList
        |> List.filter (\( _, fields ) -> List.length fields > 1)
        |> List.map (\( name, fields ) -> { name = name, fields = fields })


addField : { name : String, field : String } -> Dict String (List String) -> Dict String (List String)
addField { name, field } =
    Dict.update name (Maybe.withDefault [] >> (::) field >> Just)


{-| What the command prints about the clashes.
-}
message : List Clash -> String
message clashes =
    "Some fields of the input objects of @oneOf would have the same constructor, and the code would not compile:\n\n"
        ++ String.join "\n" (List.map (\{ name, fields } -> "- " ++ name ++ ": " ++ String.join ", and " fields) clashes)
        ++ "\n\nRename one of them in the schema, or use --one-of-as-records to write the input objects of @oneOf as records."
