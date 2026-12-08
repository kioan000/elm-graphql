module Graphql.Generator.DocComment exposing (enumDocumentation, fieldDocumentation, generate)

import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type exposing (Arg, EnumValue, Field)
import String.Interpolate exposing (interpolate)


type alias ItemDescription =
    { name : String, description : Maybe String }


hasDocs : Maybe String -> List ItemDescription -> Bool
hasDocs mainDescription itemDescriptions =
    case mainDescription of
        Just _ ->
            True

        Nothing ->
            List.filterMap .description itemDescriptions
                |> List.isEmpty
                |> not


generate : Field -> String
generate { description, args } =
    fieldItems args
        |> documentation "  - " description
        |> Maybe.map (\text -> "{-|" ++ text ++ "\n-}\n")
        |> Maybe.withDefault ""


{-| The text of the documentation comment of a field: its description, and the
description of each argument.
-}
fieldDocumentation : Field -> Maybe String
fieldDocumentation { description, args } =
    fieldItems args
        |> codegenDocumentation description


fieldItems : List Arg -> List ItemDescription
fieldItems =
    List.map (\arg -> { name = arg.name |> CamelCaseName.normalized, description = arg.description })


{-| The text of a documentation comment, without `{-|` and `-}`: the main
description, then one line for each item that has a description, starting with
the bullet. Nothing when there is no description at all.
-}
documentation : String -> Maybe String -> List ItemDescription -> Maybe String
documentation bullet mainDescription itemDescriptions =
    if hasDocs mainDescription itemDescriptions then
        Just
            ((mainDescription |> Maybe.map (\description -> " " ++ escape description) |> Maybe.withDefault "")
                ++ argsDoc bullet itemDescriptions
            )

    else
        Nothing


{-| The text of the documentation comment of an enum: its description, and the
description of each value.
-}
enumDocumentation : Maybe String -> List EnumValue -> Maybe String
enumDocumentation description enumValues =
    enumValues
        |> List.map (\enumValue -> { name = enumValue.name |> ClassCaseName.normalized, description = enumValue.description })
        |> codegenDocumentation description


{-| The text of a documentation comment for elm-codegen, whose
`Elm.withDocumentation` trims the text. With no main description, the first
item would lose its indentation and the others would keep it, and Markdown would
read them as a list inside the first item. The items have no indentation, so
they all start the same way; elm-format indents them.
-}
codegenDocumentation : Maybe String -> List ItemDescription -> Maybe String
codegenDocumentation =
    documentation "- "


argsDoc : String -> List ItemDescription -> String
argsDoc bullet args =
    case List.filterMap (argDoc bullet) args of
        [] ->
            ""

        argDocs ->
            interpolate "\n\n{0}\n" [ argDocs |> String.join "\n" ]


argDoc : String -> ItemDescription -> Maybe String
argDoc bullet { name, description } =
    Maybe.map
        (\aDescription ->
            interpolate "{0}{1} - {2}" [ bullet, name, escape aDescription ]
        )
        description


{-| A description goes inside a documentation comment, where the two
characters that open a comment would open a nested one, and the two that close
a comment would close it. The brace of each pair becomes an HTML entity:
Markdown shows it as a brace, and Elm does not see a comment. A Markdown
backslash would not do, because elm-format removes it.
-}
escape : String -> String
escape =
    String.replace "{-" "&#123;-" >> String.replace "-}" "-&#125;"
