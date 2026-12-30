module Graphql.Generator.OneOfClashes exposing (Clash, find, lines)

{-| Finds `@oneOf` fields that would get the same constructor, since that code does
not compile. For example, the field `By_Id` of `Search` and the field `id` of
`Search_By` would both give `Search_By_Id`.
-}

import Dict exposing (Dict)
import Graphql.Generator.OneOfConstructor as OneOfConstructor
import Graphql.Parser.Type exposing (TypeDefinition)


{-| A constructor, and the fields that would get it.
-}
type alias Clash =
    { name : String
    , fields : List String
    }


{-| The constructors that more than one field would get.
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


{-| One line for each clash, with the constructor and the fields that would get
it. The command prints them under the explanation of the error.
-}
lines : List Clash -> List String
lines clashes =
    List.map (\{ name, fields } -> name ++ ": " ++ String.join ", and " fields) clashes
