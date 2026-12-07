module Graphql.RawField exposing (RawField(..), name, typename)

import Graphql.Internal.Builder.Argument exposing (Argument)


type RawField
    = Composite String (List Argument) (List RawField)
    | Leaf { typeString : String, fieldName : String } (List Argument)


name : RawField -> String
name field =
    case field of
        Composite fieldName _ _ ->
            fieldName

        Leaf { fieldName } _ ->
            fieldName


typename : RawField
typename =
    Leaf { typeString = "", fieldName = "__typename" } []
