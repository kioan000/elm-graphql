module ElmApiTests exposing (all)

import ElmApi
import Expect
import Test exposing (Test, describe, test)


all : Test
all =
    describe "ElmApi.moduleApi"
        [ test "a type written in different ways gives the same line" <|
            \() ->
                Expect.equal
                    (ElmApi.moduleApi """module A exposing (a)

import Json.Decode exposing (Decoder)

a : Decoder Int
a = Debug.todo ""
""")
                    (ElmApi.moduleApi """module A exposing (a)

import Json.Decode as Decode

a : Decode.Decoder Basics.Int
a = Debug.todo ""
""")
        , test "the line resolves every name" <|
            \() ->
                ElmApi.moduleApi """module A exposing (..)

import Json.Decode as Decode

type alias Pair = ( Int, Decode.Value )

a : Pair -> List (Maybe String)
a = Debug.todo ""
"""
                    |> Expect.equal
                        (Ok
                            [ "type alias A.Pair = ( Int, Json.Decode.Value )"
                            , "A.a : A.Pair -> List (Maybe String)"
                            ]
                        )
        , test "the fields of a record are sorted" <|
            \() ->
                ElmApi.moduleApi """module A exposing (Options)

type alias Options a = { b : Int, a : a }
"""
                    |> Expect.equal (Ok [ "type alias A.Options a = { a : a, b : Int }" ])
        , test "type variables are renamed in order of appearance" <|
            \() ->
                ElmApi.moduleApi """module A exposing (map)

map : (decodesTo -> mapsTo) -> List decodesTo -> List mapsTo
map = Debug.todo ""
"""
                    |> Expect.equal (Ok [ "A.map : (a -> b) -> List a -> List b" ])
        , test "only what the module exposes is part of the API" <|
            \() ->
                ElmApi.moduleApi """module A exposing (Opaque, Open(..), shown)

type Opaque = Opaque Int

type Open = One | Two String

shown : Int
shown = hidden

hidden : Int
hidden = 1
"""
                    |> Expect.equal
                        (Ok
                            [ "type A.Opaque"
                            , "type A.Open = One | Two String"
                            , "A.shown : Int"
                            ]
                        )
        , test "an exposed value without a type annotation is an error" <|
            \() ->
                ElmApi.moduleApi """module A exposing (a)

a = 1
"""
                    |> Expect.err
        , test "a type that the file cannot see is an error" <|
            \() ->
                ElmApi.moduleApi """module A exposing (a)

import Other exposing (..)

a : Thing
a = Debug.todo ""
"""
                    |> Expect.err
        ]
