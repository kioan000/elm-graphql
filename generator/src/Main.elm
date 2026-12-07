port module Main exposing (main)

{-| The elm-graphql command. It parses the command line, asks Node for the
schema, generates the Elm modules from it, and asks Node to write them.

Node does the work that Elm cannot do: reading files, fetching the schema,
writing and formatting the generated files. The two sides talk through ports.
`generator/node/cli.ts` starts this program and answers its requests.

-}

import Cli.Option as Option
import Cli.OptionsParser as OptionsParser exposing (with)
import Cli.Program as Program
import Cli.Validate
import Dict exposing (Dict)
import Graphql.Parser
import Json.Decode as Decode exposing (Decoder)
import Json.Encode
import ModuleName exposing (ModuleName(..))
import Result.Extra
import String.Interpolate exposing (interpolate)



-- PORTS


{-| Prints a message of the command line parser, such as the help, and exits with code 1.
-}
port printAndExitFailure : String -> Cmd msg


{-| Prints a message of the command line parser, such as the version, and exits with code 0.
-}
port printAndExitSuccess : String -> Cmd msg


{-| Prints an error with a title and exits with code 1.
-}
port exitWithError : { title : String, body : String } -> Cmd msg


{-| Asks Node for some work. Each request is an object with a `type_`:

  - `IntrospectSchemaFromUrl`, `IntrospectSchemaFromFile` and `SchemaFromFile`
    get the introspection JSON of the schema, which comes back through `gotSchema`;
  - `WriteGeneratedFiles` writes the generated files and formats them.

-}
port request : Json.Encode.Value -> Cmd msg


{-| The introspection JSON of the schema, after a request for it.
-}
port gotSchema : (Json.Encode.Value -> msg) -> Sub msg



-- PROGRAM


type Msg
    = GotSchema Json.Encode.Value


main : Program.StatefulProgram () Msg CliOptions {}
main =
    Program.stateful
        { printAndExitFailure = printAndExitFailure
        , printAndExitSuccess = printAndExitSuccess
        , init = \_ options -> ( (), request (schemaRequest options) )
        , update = \options (GotSchema introspectionJson) () -> ( (), generate (generateOptions options) introspectionJson )
        , subscriptions = \() -> gotSchema GotSchema
        , config = program
        }


{-| The request for the schema, from the options of the command line.
-}
schemaRequest : CliOptions -> Json.Encode.Value
schemaRequest cliOptions =
    case cliOptions of
        FromUrl options ->
            Json.Encode.object
                [ ( "type_", Json.Encode.string "IntrospectSchemaFromUrl" )
                , ( "graphqlUrl", Json.Encode.string options.url )
                , ( "excludeDeprecated", Json.Encode.bool options.excludeDeprecated )
                , ( "outputPath", Json.Encode.string options.outputPath )
                , ( "baseModule", Json.Encode.list Json.Encode.string options.base )
                , ( "headers", Json.Encode.dict identity Json.Encode.string options.headers )
                , ( "customDecodersModule", encodeCustomDecodersModule options )
                ]

        FromIntrospectionFile options ->
            Json.Encode.object
                [ ( "type_", Json.Encode.string "IntrospectSchemaFromFile" )
                , ( "introspectionFilePath", Json.Encode.string options.file )
                , ( "outputPath", Json.Encode.string options.outputPath )
                , ( "baseModule", Json.Encode.list Json.Encode.string options.base )
                , ( "customDecodersModule", encodeCustomDecodersModule options )
                ]

        FromSchemaFile options ->
            Json.Encode.object
                [ ( "type_", Json.Encode.string "SchemaFromFile" )
                , ( "schemaFilePath", Json.Encode.string options.file )
                , ( "outputPath", Json.Encode.string options.outputPath )
                , ( "baseModule", Json.Encode.list Json.Encode.string options.base )
                , ( "customDecodersModule", encodeCustomDecodersModule options )
                ]


{-| The scalar codecs module to check after the generation, unless `--skip-validation`.
-}
encodeCustomDecodersModule : { options | skipValidation : Bool, scalarCodecsModule : Maybe ModuleName } -> Json.Encode.Value
encodeCustomDecodersModule options =
    if options.skipValidation then
        Json.Encode.null

    else
        options.scalarCodecsModule
            |> Maybe.map (ModuleName.toString >> Json.Encode.string)
            |> Maybe.withDefault Json.Encode.null


type alias GenerateOptions =
    { apiSubmodule : List String
    , scalarCodecsModule : Maybe ModuleName
    , skipElmFormat : Bool
    , outputPath : String
    }


generateOptions : CliOptions -> GenerateOptions
generateOptions cliOptions =
    case cliOptions of
        FromUrl options ->
            { apiSubmodule = options.base
            , scalarCodecsModule = options.scalarCodecsModule
            , skipElmFormat = options.skipElmFormat
            , outputPath = options.outputPath
            }

        FromIntrospectionFile options ->
            { apiSubmodule = options.base
            , scalarCodecsModule = options.scalarCodecsModule
            , skipElmFormat = options.skipElmFormat
            , outputPath = options.outputPath
            }

        FromSchemaFile options ->
            { apiSubmodule = options.base
            , scalarCodecsModule = options.scalarCodecsModule
            , skipElmFormat = options.skipElmFormat
            , outputPath = options.outputPath
            }


{-| Generates the modules from the introspection JSON and asks Node to write them.
-}
generate : GenerateOptions -> Json.Encode.Value -> Cmd msg
generate { apiSubmodule, scalarCodecsModule, skipElmFormat, outputPath } introspectionQueryJson =
    let
        decoder : Decoder (Dict String String)
        decoder =
            Graphql.Parser.decoder
                { apiSubmodule = apiSubmodule
                , scalarCodecsModule = scalarCodecsModule
                }
    in
    case Decode.decodeValue decoder introspectionQueryJson of
        Ok fields ->
            Json.Encode.object
                [ ( "type_", Json.Encode.string "WriteGeneratedFiles" )
                , ( "generatedFile", Json.Encode.dict identity Json.Encode.string fields )
                , ( "skipElmFormat", Json.Encode.bool skipElmFormat )
                , ( "baseModule", Json.Encode.list Json.Encode.string apiSubmodule )
                , ( "outputPath", Json.Encode.string outputPath )
                , ( "customDecodersModule", scalarCodecsModule |> Maybe.map ModuleName.toString |> Maybe.withDefault "" |> Json.Encode.string )
                ]
                |> request

        Err error ->
            exitWithError
                { title = "Invalid introspection schema"
                , body =
                    """I couldn't understand the JSON for this schema. Here are some reasons this could fail:

- You may have provided a part of the introspection schema that is incomplete or invalid. Be sure you got it using the correct introspection query, or consider using another option like `elm-graphql --schema-file` if you want to use SDL syntax instead of JSON.
- Perhaps the schema is invalid (even well-established tools sometimes generate incorrect values)
- Or perhaps there's an issue with elm-graphql



            """ ++ Decode.errorToString error
                }



-- COMMAND LINE


type CliOptions
    = FromUrl UrlArgs
    | FromIntrospectionFile FileArgs
    | FromSchemaFile FileArgs


type alias UrlArgs =
    { url : String
    , base : List String
    , outputPath : String
    , excludeDeprecated : Bool
    , headers : Dict String String
    , scalarCodecsModule : Maybe ModuleName
    , skipElmFormat : Bool
    , skipValidation : Bool
    }


type alias FileArgs =
    { file : String
    , base : List String
    , outputPath : String
    , scalarCodecsModule : Maybe ModuleName
    , skipElmFormat : Bool
    , skipValidation : Bool
    }


parseHeaders : List String -> Result String (Dict String String)
parseHeaders headers =
    headers
        |> List.map parseHeader
        |> Result.Extra.combine
        |> Result.map Dict.fromList


parseHeader : String -> Result String ( String, String )
parseHeader header =
    case String.split ":" header of
        key :: valueHead :: valueTail ->
            Ok ( key, String.join ":" (valueHead :: valueTail) )

        _ ->
            interpolate "Could not parse header `{0}`. Must be of form `<key>: <value>`, for example `authorization: Bearer abcdefg1234567`."
                [ header ]
                |> Err


program : Program.Config CliOptions
program =
    Program.config
        |> Program.add
            (OptionsParser.build UrlArgs
                |> with (Option.requiredPositionalArg "url")
                |> with baseOption
                |> with outputPathOption
                |> with (Option.flag "exclude-deprecated")
                |> with
                    (Option.keywordArgList "header"
                        |> Option.validateMap parseHeaders
                    )
                |> with scalarCodecsOption
                |> with skipElmFormatOption
                |> with skipScalarCodecValidationOption
                |> OptionsParser.withDoc "generate files based on the schema at `url`"
                |> OptionsParser.map FromUrl
            )
        |> Program.add
            (OptionsParser.build FileArgs
                |> with (Option.requiredKeywordArg "introspection-file")
                |> with baseOption
                |> with outputPathOption
                |> with scalarCodecsOption
                |> with skipElmFormatOption
                |> with skipScalarCodecValidationOption
                |> OptionsParser.map FromIntrospectionFile
            )
        |> Program.add
            (OptionsParser.build FileArgs
                |> with (Option.requiredKeywordArg "schema-file")
                |> with baseOption
                |> with outputPathOption
                |> with scalarCodecsOption
                |> with skipElmFormatOption
                |> with skipScalarCodecValidationOption
                |> OptionsParser.map FromSchemaFile
            )


scalarCodecsOption : Option.Option (Maybe String) (Maybe ModuleName) Option.BeginningOption
scalarCodecsOption =
    Option.optionalKeywordArg "scalar-codecs"
        |> Option.validateIfPresent validateModuleName
        |> Option.map (Maybe.map (String.split "."))
        |> Option.map (Maybe.map ModuleName.fromList)


skipElmFormatOption : Option.Option Bool Bool Option.BeginningOption
skipElmFormatOption =
    Option.flag "skip-elm-format"


skipScalarCodecValidationOption : Option.Option Bool Bool Option.BeginningOption
skipScalarCodecValidationOption =
    Option.flag "skip-validation"


outputPathOption : Option.Option (Maybe String) String Option.BeginningOption
outputPathOption =
    Option.optionalKeywordArg "output" |> Option.withDefault "./src"


baseOption : Option.Option (Maybe String) (List String) Option.BeginningOption
baseOption =
    Option.optionalKeywordArg "base"
        |> Option.validateIfPresent validateModuleName
        |> Option.map (Maybe.map (String.split "."))
        |> Option.withDefault [ "Api" ]


validateModuleName : String -> Cli.Validate.ValidationResult
validateModuleName =
    Cli.Validate.regexWithMessage "I expected an Elm module name" "^[A-Z][A-Za-z_]*(\\.[A-Z][A-Za-z_]*)*$"
