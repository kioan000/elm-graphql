module Graphql.Generator.DocComment exposing (enumDocumentation, generate)

import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type exposing (EnumValue, Field)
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
    generate_ description (args |> List.map (\arg -> { name = arg.name |> CamelCaseName.normalized, description = arg.description }))


generate_ : Maybe String -> List ItemDescription -> String
generate_ mainDescription itemDescriptions =
    documentation mainDescription itemDescriptions
        |> Maybe.map (\text -> "{-|" ++ text ++ "\n-}\n")
        |> Maybe.withDefault ""


{-| The text of a documentation comment, without `{-|` and `-}`: the main
description, then one line for each item that has a description. Nothing when
there is no description at all.
-}
documentation : Maybe String -> List ItemDescription -> Maybe String
documentation mainDescription itemDescriptions =
    if hasDocs mainDescription itemDescriptions then
        Just
            ((mainDescription |> Maybe.map (\description -> " " ++ escape description) |> Maybe.withDefault "")
                ++ argsDoc itemDescriptions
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
        |> documentation description


argsDoc : List ItemDescription -> String
argsDoc args =
    case List.filterMap argDoc args of
        [] ->
            ""

        argDocs ->
            interpolate "\n\n{0}\n" [ argDocs |> String.join "\n" ]


argDoc : ItemDescription -> Maybe String
argDoc { name, description } =
    Maybe.map
        (\aDescription ->
            interpolate "  - {0} - {1}" [ name, escape aDescription ]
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
