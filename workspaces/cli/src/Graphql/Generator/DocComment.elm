module Graphql.Generator.DocComment exposing (enumDocumentation, fieldDocumentation, oneOfDocumentation)

{-| The text of the documentation comments of the generated code, from the
descriptions of the schema.
-}

import Graphql.Parser.CamelCaseName as CamelCaseName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Graphql.Parser.Type exposing (EnumValue, Field)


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


{-| The text of the documentation comment of a field: its description, and the
description of each argument.
-}
fieldDocumentation : Field -> Maybe String
fieldDocumentation { description, args } =
    args
        |> List.map (\arg -> { name = arg.name |> CamelCaseName.normalized, description = arg.description })
        |> documentation description


{-| The text of the documentation comment of an enum: its description, and the
description of each value.
-}
enumDocumentation : Maybe String -> List EnumValue -> Maybe String
enumDocumentation description enumValues =
    enumValues
        |> List.map (\enumValue -> { name = enumValue.name |> ClassCaseName.normalized, description = enumValue.description })
        |> documentation description


{-| The text of the documentation comment of an input object with `@oneOf`: the
given main description, and the description of each field, after the name of
its constructor.
-}
oneOfDocumentation : String -> List { constructor : String, description : Maybe String } -> String
oneOfDocumentation mainDescription constructors =
    " "
        ++ escape mainDescription
        ++ (constructors
                |> List.map (\{ constructor, description } -> { name = constructor, description = description })
                |> argsDoc
           )


{-| The text of a documentation comment, without `{-|` and `-}`: the main
description, then one line for each item that has a description. Nothing when
there is no description at all.

The items have no indentation: `Elm.withDocumentation` of elm-codegen trims the
text, so with no main description the first item would lose its indentation and
the others would keep it, and Markdown would read them as a list inside the
first item. elm-format indents them.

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


argsDoc : List ItemDescription -> String
argsDoc args =
    case List.filterMap argDoc args of
        [] ->
            ""

        argDocs ->
            "\n\n" ++ String.join "\n" argDocs ++ "\n"


argDoc : ItemDescription -> Maybe String
argDoc { name, description } =
    Maybe.map
        (\aDescription ->
            "- " ++ name ++ " - " ++ escape aDescription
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
