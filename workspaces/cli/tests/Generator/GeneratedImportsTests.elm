module Generator.GeneratedImportsTests exposing (all)

import Elm
import Elm.Annotation as Type
import Expect
import Gen.Json.Decode as Decode
import Graphql.Generator.GeneratedImports as GeneratedImports
import Test exposing (Test, describe, test)


all : Test
all =
    describe "GeneratedImports"
        [ test "writes by name what an import exposes, and exposes it" <|
            \() ->
                [ Decode.string |> Elm.withType (Decode.annotation_.decoder Type.string) |> Elm.declaration "name" ]
                    |> GeneratedImports.file [ "Api", "Thing" ] [ GeneratedImports.jsonDecode ]
                    |> Expect.all
                        [ String.contains "import Json.Decode as Decode exposing (Decoder)\n" >> Expect.equal True
                        , String.contains "name : Decoder String" >> Expect.equal True
                        ]
        , test "does not expose what the code does not use" <|
            \() ->
                [ Decode.call_.decodeString Decode.string (Elm.string "\"a\"") |> Elm.declaration "name" ]
                    |> GeneratedImports.file [ "Api", "Thing" ] [ GeneratedImports.jsonDecode ]
                    |> String.contains "import Json.Decode as Decode\n"
                    |> Expect.equal True
        , test "leaves comments and literals as they are" <|
            \() ->
                [ Elm.string "Decode.Decoder {- \" Decode.Decoder"
                    |> Elm.declaration "text"
                    |> Elm.withDocumentation "A Decode.Decoder -- {- Decode.Decoder -}"
                , Decode.string |> Elm.withType (Decode.annotation_.decoder Type.string) |> Elm.declaration "name"
                ]
                    |> GeneratedImports.file [ "Api", "Thing" ] [ GeneratedImports.jsonDecode ]
                    |> Expect.all
                        [ String.contains "\"Decode.Decoder {- \\\" Decode.Decoder\"" >> Expect.equal True
                        , String.contains "A Decode.Decoder -- {- Decode.Decoder -}" >> Expect.equal True
                        , String.contains "name : Decoder String" >> Expect.equal True
                        ]
        ]
