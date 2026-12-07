port module ElmApi.Worker exposing (main)

{-| Runs elm-api for Node. The flags say what to do; the result goes out through
one of two ports. `api.ts` starts it.

  - `"api"`: the API lines of the `expected` files (`ElmApi.extract`);
  - `"compare"`: the differences between the `expected` and the `actual` files
    (`ElmApi.Compare.sameFiles`), none when they are the same program. The
    `known` files only tell the constructors of their custom types.

-}

import ElmApi exposing (SourceFile)
import ElmApi.Compare as Compare


port succeeded : List String -> Cmd msg


port failed : List String -> Cmd msg


type alias Flags =
    { command : String
    , expected : List SourceFile
    , actual : List SourceFile
    , known : List SourceFile
    , documentation : Bool
    }


main : Program Flags () ()
main =
    Platform.worker
        { init = \flags -> ( (), run flags )
        , update = \_ model -> ( model, Cmd.none )
        , subscriptions = \_ -> Sub.none
        }


documentation : Bool -> Compare.Documentation
documentation compare =
    if compare then
        Compare.CompareDocumentation

    else
        Compare.IgnoreDocumentation


run : Flags -> Cmd msg
run flags =
    case flags.command of
        "compare" ->
            case Compare.sameFiles { knownTypes = Compare.knownTypesOf (List.map .source flags.known), documentation = documentation flags.documentation } (List.map .source flags.expected) (List.map .source flags.actual) of
                [] ->
                    succeeded []

                differences ->
                    failed differences

        _ ->
            case ElmApi.extract flags.expected of
                Ok lines ->
                    succeeded lines

                Err errors ->
                    failed errors
