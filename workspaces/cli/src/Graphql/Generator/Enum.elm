module Graphql.Generator.Enum exposing (generate)

{-| The module of a GraphQL enum: a custom type with a constructor for each
value, the list of the values, a decoder, and the conversions to and from the
strings that the server uses.
-}

import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Case
import Elm.Op
import Gen.Json.Decode as Decode
import Graphql.Generator.DocComment as DocComment
import Graphql.Generator.GeneratedImports as GeneratedImports
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)
import Graphql.Parser.Type exposing (EnumValue)


generate : ClassCaseName -> List String -> List EnumValue -> Maybe String -> String
generate enumName moduleName enumValues description =
    let
        enum : Enum
        enum =
            { name = ClassCaseName.normalized enumName
            , annotation = Type.named [] (ClassCaseName.normalized enumName)
            , values = List.map value enumValues
            }
    in
    [ Elm.group [ enumType enum (DocComment.enumDocumentation description enumValues), list enum ]
    , Elm.group [ decoder enum, toString enum, fromString enum ]
    ]
        |> GeneratedImports.file moduleName [ GeneratedImports.jsonDecode ]


type alias Enum =
    { name : String
    , annotation : Type.Annotation
    , values : List Value
    }


{-| A value of the enum: the name of its constructor, and the string the server
uses for it.
-}
type alias Value =
    { constructor : String
    , raw : String
    }


value : EnumValue -> Value
value enumValue =
    { constructor = ClassCaseName.normalized enumValue.name
    , raw = ClassCaseName.raw enumValue.name
    }


enumType : Enum -> Maybe String -> Elm.Declaration
enumType enum documentation =
    enum.values
        |> List.map (.constructor >> Elm.variant)
        |> Elm.customType enum.name
        |> withDocumentation documentation
        |> Elm.exposeConstructor


withDocumentation : Maybe String -> Elm.Declaration -> Elm.Declaration
withDocumentation documentation declaration =
    documentation
        |> Maybe.map (\text -> Elm.withDocumentation text declaration)
        |> Maybe.withDefault declaration


list : Enum -> Elm.Declaration
list enum =
    enum.values
        |> List.map (.constructor >> Elm.val)
        |> Elm.list
        |> Elm.withType (Type.list enum.annotation)
        |> Elm.declaration "list"
        |> Elm.expose


decoder : Enum -> Elm.Declaration
decoder enum =
    Decode.string
        |> Elm.Op.pipe (Elm.apply Decode.values_.andThen [ Elm.fn (Elm.Arg.var "string") (decodeValue enum) ])
        |> Elm.withType (Decode.annotation_.decoder enum.annotation)
        |> Elm.declaration "decoder"
        |> Elm.expose


{-| The body of the decoder, once it has the string: the constructor of the
value, or a failure.
-}
decodeValue : Enum -> Elm.Expression -> Elm.Expression
decodeValue enum string =
    Elm.Case.string string
        { cases = List.map (\{ constructor, raw } -> ( raw, Decode.succeed (Elm.val constructor) )) enum.values
        , otherwise = Decode.call_.fail (invalidValue enum.name string)
        }


{-| The message of a decoder that gets a string that is not a value of the
enum. `++` groups to the right, as when it is written without parentheses.
-}
invalidValue : String -> Elm.Expression -> Elm.Expression
invalidValue enumName string =
    Elm.string " try re-running the @dillonkearns/elm-graphql CLI "
        |> Elm.Op.append string
        |> Elm.Op.append (Elm.string ("Invalid " ++ enumName ++ " type, "))


toString : Enum -> Elm.Declaration
toString enum =
    Elm.fn (Elm.Arg.var "enum____")
        (\subject ->
            enum.values
                |> List.map (\{ constructor, raw } -> Elm.Case.branch (Elm.Arg.customType constructor ()) (\() -> Elm.string raw))
                |> Elm.Case.custom subject enum.annotation
        )
        |> Elm.withType (Type.function [ enum.annotation ] Type.string)
        |> Elm.declaration "toString"
        |> Elm.withDocumentation "Convert from the union type representing the Enum to a string that the GraphQL server will recognize."
        |> Elm.expose


fromString : Enum -> Elm.Declaration
fromString enum =
    Elm.fn (Elm.Arg.var "enumString____")
        (\subject ->
            Elm.Case.string subject
                { cases = List.map (\{ constructor, raw } -> ( raw, Elm.just (Elm.val constructor) )) enum.values
                , otherwise = Elm.nothing
                }
        )
        |> Elm.withType (Type.function [ Type.string ] (Type.maybe enum.annotation))
        |> Elm.declaration "fromString"
        |> Elm.withDocumentation fromStringDocumentation
        |> Elm.expose


fromStringDocumentation : String
fromStringDocumentation =
    """Convert from a String representation to an elm representation enum.
This is the inverse of the Enum `toString` function. So you can call `toString` and then convert back `fromString` safely.

    Swapi.Enum.Episode.NewHope
        |> Swapi.Enum.Episode.toString
        |> Swapi.Enum.Episode.fromString
        == Just NewHope

This can be useful for generating Strings to use for <select> menus to check which item was selected.
"""
