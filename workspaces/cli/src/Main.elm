port module Main exposing (main)

{-| The generator of elm-graphql.

`node/cli.ts` reads the command line, gets the schema and starts this
program with them as flags. The program generates the Elm modules and sends them
back through `generated`, and Node writes them. It does no input or output of its
own.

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


{-| An error with a title, which Node prints before it exits with code 1.
-}
port failed : { title : String, body : String } -> Cmd msg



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
                { title = "Unexpected error"
                , body = "The command started the generator with flags it does not understand:\n\n" ++ Decode.errorToString error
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
                        { title = "Names that clash"
                        , body = OneOfClashes.message clashes
                        }

                Err error ->
                    failed
                        { title = "Invalid introspection schema"
                        , body = invalidSchemaMessage ++ Decode.errorToString error
                        }


invalidSchemaMessage : String
invalidSchemaMessage =
    """I couldn't understand the JSON for this schema. Here are some reasons this could fail:

- You may have provided a part of the introspection schema that is incomplete or invalid. Be sure you got it using the correct introspection query, or consider using another option like `elm-graphql --schema-file` if you want to use SDL syntax instead of JSON.
- Perhaps the schema is invalid (even well-established tools sometimes generate incorrect values)
- Or perhaps there's an issue with elm-graphql



            """
