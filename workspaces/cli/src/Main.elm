port module Main exposing (main)

{-| The generator of elm-graphql.

`node/generator.ts` starts this program with the schema and the options as
flags. The program generates the Elm modules and sends them back through
`generated`, and Node writes them. It does no input or output of its own.

-}

import Graphql.Generator.OneOfClashes as OneOfClashes
import Graphql.Parser
import Json.Decode as Decode exposing (Decoder)
import Json.Encode as Encode
import ModuleName



-- PORTS


{-| The generated modules, as an object from file paths to their code.
-}
port generated : Encode.Value -> Cmd msg


{-| Why the generation failed: `error` is `InvalidFlags`, `NamesClash` or
`InvalidIntrospection`, and `message` gives the detail. Node turns it into a
`GenerateError`, in `node/generate-error.ts`.
-}
port failed : { error : String, message : String } -> Cmd msg



-- PROGRAM


main : Program Decode.Value () Never
main =
    Platform.worker
        { init = \flags -> ( (), generate flags )
        , update = \_ model -> ( model, Cmd.none )
        , subscriptions = \_ -> Sub.none
        }


{-| The flags of the program:

  - `apiSubmodule`: the modules of `--base`, such as `[ "Api" ]`;
  - `scalarCodecsModule`: the module of `--scalar-codecs`, or `null`;
  - `oneOf`: true unless `--one-of-as-records`: input objects with `@oneOf`
    become custom types;
  - `introspection`: the introspection JSON of the schema.

-}
type alias Flags =
    { apiSubmodule : List String
    , scalarCodecsModule : Maybe (List String)
    , oneOf : Bool
    , introspection : Decode.Value
    }


flagsDecoder : Decoder Flags
flagsDecoder =
    Decode.map4 Flags
        (Decode.field "apiSubmodule" (Decode.list Decode.string))
        (Decode.field "scalarCodecsModule" (Decode.nullable (Decode.list Decode.string)))
        (Decode.field "oneOf" Decode.bool)
        (Decode.field "introspection" Decode.value)


{-| Generates the modules from the introspection JSON and sends them to Node.
-}
generate : Decode.Value -> Cmd msg
generate flagsJson =
    case Decode.decodeValue flagsDecoder flagsJson of
        Err error ->
            failed
                { error = "InvalidFlags"
                , message = Decode.errorToString error
                }

        Ok flags ->
            let
                decoder =
                    Graphql.Parser.decoder
                        { apiSubmodule = flags.apiSubmodule
                        , scalarCodecsModule = Maybe.map ModuleName.fromList flags.scalarCodecsModule
                        , oneOf = flags.oneOf
                        }
            in
            case Decode.decodeValue decoder flags.introspection of
                Ok (Ok files) ->
                    generated (Encode.dict identity Encode.string files)

                Ok (Err clashes) ->
                    failed
                        { error = "NamesClash"
                        , message = String.join "\n" (OneOfClashes.lines clashes)
                        }

                Err error ->
                    failed
                        { error = "InvalidIntrospection"
                        , message = Decode.errorToString error
                        }
