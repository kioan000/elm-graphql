module Graphql.Parser exposing (decoder)

import Dict exposing (Dict)
import Graphql.Generator.Group exposing (IntrospectionData, sortedIntrospectionData)
import Graphql.Generator.OneOfClashes as OneOfClashes exposing (Clash)
import Graphql.Parser.Type as Type
import Json.Decode as Decode exposing (Decoder)
import ModuleName exposing (ModuleName)


{-| The generated files, or the constructors of `@oneOf` that would clash.
-}
decoder :
    { apiSubmodule : List String
    , scalarCodecsModule : Maybe ModuleName
    , oneOf : Bool
    }
    -> Decoder (Result (List Clash) (Dict String String))
decoder options =
    Decode.map4 sortedIntrospectionData
        (Type.decoder { oneOf = options.oneOf }
            |> Decode.list
            |> Decode.at [ "__schema", "types" ]
        )
        (Decode.at [ "__schema", "queryType", "name" ] Decode.string)
        (Decode.maybe (Decode.at [ "__schema", "mutationType", "name" ] Decode.string))
        (Decode.maybe (Decode.at [ "__schema", "subscriptionType", "name" ] Decode.string))
        |> Decode.map (generate options)


generate : { options | apiSubmodule : List String, scalarCodecsModule : Maybe ModuleName } -> IntrospectionData -> Result (List Clash) (Dict String String)
generate options introspectionData =
    case OneOfClashes.find introspectionData.typeDefinitions of
        [] ->
            introspectionData
                |> Graphql.Generator.Group.generateFiles
                    { apiSubmodule = options.apiSubmodule
                    , scalarCodecsModule = options.scalarCodecsModule
                    }
                |> Ok

        clashes ->
            Err clashes
