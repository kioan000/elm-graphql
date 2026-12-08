module Graphql.Generator.GeneratedImports exposing
    ( Import, file
    , jsonDecode, jsonEncode, builderObject, codec, scalar
    , builderArgument, internalEncode, optionalArgument, selectionSet, operation
    )

{-| The imports of the generated code, as the generator wrote them before
elm-codegen: some modules have an alias, and expose the types and constructors
that the code uses by name, such as `SelectionSet String RootQuery` instead of
`Graphql.SelectionSet.SelectionSet String Graphql.Operation.RootQuery`.

elm-codegen writes only the imports that the code uses, and never `exposing`:
it writes every name with its module, or with the alias of its module. `file`
writes the file with elm-codegen, then writes by name what the imports expose,
and adds to each import what it exposes. An import exposes only the names the
code uses.

`file` also takes out the empty lines between the lines `@docs` of the
documentation of the module.

@docs Import, file


## Imports

@docs jsonDecode, jsonEncode, builderObject, codec, scalar
@docs builderArgument, internalEncode, optionalArgument, selectionSet, operation

-}

import Dict exposing (Dict)
import Elm
import Set exposing (Set)


{-| An import: its module, its alias, and what it exposes. A type can expose its
constructors too, as `OptionalArgument(..)`.
-}
type alias Import =
    { moduleName : List String
    , alias : Maybe String
    , exposing_ : List Exposed
    }


type alias Exposed =
    { name : String
    , constructors : List String
    }


{-| `import Json.Decode as Decode exposing (Decoder)`
-}
jsonDecode : Import
jsonDecode =
    { moduleName = [ "Json", "Decode" ]
    , alias = Just "Decode"
    , exposing_ = [ { name = "Decoder", constructors = [] } ]
    }


{-| `import Json.Encode as Encode`
-}
jsonEncode : Import
jsonEncode =
    { moduleName = [ "Json", "Encode" ], alias = Just "Encode", exposing_ = [] }


{-| `import Graphql.Internal.Builder.Object as Object`
-}
builderObject : Import
builderObject =
    { moduleName = [ "Graphql", "Internal", "Builder", "Object" ], alias = Just "Object", exposing_ = [] }


{-| `import Graphql.Codec exposing (Codec)`
-}
codec : Import
codec =
    { moduleName = [ "Graphql", "Codec" ], alias = Nothing, exposing_ = [ { name = "Codec", constructors = [] } ] }


{-| `import Graphql.Internal.Builder.Argument as Argument exposing (Argument)`
-}
builderArgument : Import
builderArgument =
    { moduleName = [ "Graphql", "Internal", "Builder", "Argument" ]
    , alias = Just "Argument"
    , exposing_ = [ { name = "Argument", constructors = [] } ]
    }


{-| `import Graphql.Internal.Encode as Encode exposing (Value)`
-}
internalEncode : Import
internalEncode =
    { moduleName = [ "Graphql", "Internal", "Encode" ]
    , alias = Just "Encode"
    , exposing_ = [ { name = "Value", constructors = [] } ]
    }


{-| `import Graphql.OptionalArgument exposing (OptionalArgument(..))`
-}
optionalArgument : Import
optionalArgument =
    { moduleName = [ "Graphql", "OptionalArgument" ]
    , alias = Nothing
    , exposing_ = [ { name = "OptionalArgument", constructors = [ "Present", "Absent", "Null" ] } ]
    }


{-| `import Graphql.SelectionSet exposing (SelectionSet)`
-}
selectionSet : Import
selectionSet =
    { moduleName = [ "Graphql", "SelectionSet" ]
    , alias = Nothing
    , exposing_ = [ { name = "SelectionSet", constructors = [] } ]
    }


{-| `import Graphql.Operation exposing (RootMutation, RootQuery, RootSubscription)`
-}
operation : Import
operation =
    { moduleName = [ "Graphql", "Operation" ]
    , alias = Nothing
    , exposing_ =
        [ { name = "RootMutation", constructors = [] }
        , { name = "RootQuery", constructors = [] }
        , { name = "RootSubscription", constructors = [] }
        ]
    }


{-| `import Api.Scalar exposing (defaultCodecs)`, for the given base module.
-}
scalar : List String -> Import
scalar apiSubmodule =
    { moduleName = apiSubmodule ++ [ "Scalar" ]
    , alias = Nothing
    , exposing_ = [ { name = "defaultCodecs", constructors = [] } ]
    }


{-| The text of a module, with these imports.
-}
file : List String -> List Import -> List Elm.Declaration -> String
file moduleName imports declarations =
    let
        written : String
        written =
            declarations
                |> Elm.fileWith moduleName
                    { docs = ""
                    , aliases = List.filterMap (\import_ -> Maybe.map (Tuple.pair import_.moduleName) import_.alias) imports
                    }
                |> .contents

        ( code, used ) =
            byName (qualifiedNames imports) written
    in
    code
        |> String.lines
        |> List.map (importLine imports used)
        |> moduleDocumentation
        |> String.join "\n"


{-| The lines of the file, without the empty lines between two lines `@docs` of
the documentation of the module: elm-codegen writes one between two groups of
declarations, and one group of the generated code is often a single field.
-}
moduleDocumentation : List String -> List String
moduleDocumentation =
    withoutEmptyDocsLines []


{-| `kept` is the lines so far, reversed: the recursion is a loop, for files of
thousands of lines.
-}
withoutEmptyDocsLines : List String -> List String -> List String
withoutEmptyDocsLines kept lines =
    case lines of
        first :: "" :: ((third :: _) as rest) ->
            if String.startsWith "@docs " first && String.startsWith "@docs " third then
                withoutEmptyDocsLines (first :: kept) rest

            else
                withoutEmptyDocsLines ("" :: first :: kept) rest

        first :: rest ->
            withoutEmptyDocsLines (first :: kept) rest

        [] ->
            List.reverse kept


{-| Each name that an import exposes, as elm-codegen writes it, with the alias
of its module or with its module, to the name alone.
-}
qualifiedNames : List Import -> Dict String String
qualifiedNames imports =
    imports
        |> List.concatMap
            (\import_ ->
                import_.exposing_
                    |> List.concatMap (\exposed -> exposed.name :: exposed.constructors)
                    |> List.map (\name -> ( qualifier import_ ++ "." ++ name, name ))
            )
        |> Dict.fromList


qualifier : Import -> String
qualifier import_ =
    import_.alias |> Maybe.withDefault (String.join "." import_.moduleName)


{-| The line of an import that elm-codegen wrote, with what the import exposes
among the names that the code uses.
-}
importLine : List Import -> Set String -> String -> String
importLine imports used line =
    imports
        |> List.filter (\import_ -> line == codegenImport import_)
        |> List.head
        |> Maybe.map (render used)
        |> Maybe.withDefault line


codegenImport : Import -> String
codegenImport import_ =
    "import "
        ++ String.join "." import_.moduleName
        ++ (import_.alias |> Maybe.map ((++) " as ") |> Maybe.withDefault "")


render : Set String -> Import -> String
render used import_ =
    case List.filterMap (exposedText used) import_.exposing_ of
        [] ->
            codegenImport import_

        exposed ->
            codegenImport import_ ++ " exposing (" ++ String.join ", " exposed ++ ")"


exposedText : Set String -> Exposed -> Maybe String
exposedText used exposed =
    if List.any (\name -> Set.member name used) (exposed.name :: exposed.constructors) then
        Just
            (if exposed.constructors == [] then
                exposed.name

             else
                exposed.name ++ "(..)"
            )

    else
        Nothing



-- WRITING NAMES BY NAME


{-| Where the scan is in the text: in code, or in a comment or a literal, where
nothing changes.
-}
type Mode
    = Code
    | LineComment
    | BlockComment Int
    | SingleString
    | TripleString
    | CharLiteral


{-| The text, with the qualified names of the code replaced by name, and the
names that it replaced. Comments and literals do not change.
-}
byName : Dict String String -> String -> ( String, Set String )
byName names text =
    loop names { mode = Code, word = [], out = [], used = Set.empty } (String.toList text)


{-| Where the scan is: its mode, the qualified name being read and the text so
far, both reversed, and the names replaced so far.
-}
type alias State =
    { mode : Mode
    , word : List Char
    , out : List Char
    , used : Set String
    }


{-| One step after the other: a loop, which does not grow the stack.
-}
loop : Dict String String -> State -> List Char -> ( String, Set String )
loop names state input =
    case input of
        [] ->
            let
                done : State
                done =
                    flush names state
            in
            ( String.fromList (List.reverse done.out), done.used )

        _ ->
            let
                ( next, rest ) =
                    step names state input
            in
            loop names next rest


{-| Reads one character, or the two or three that start or end a comment or a
literal.
-}
step : Dict String String -> State -> List Char -> ( State, List Char )
step names state input =
    case ( state.mode, input ) of
        ( Code, c :: rest ) ->
            if Char.isAlphaNum c || c == '_' || c == '.' then
                ( { state | word = c :: state.word }, rest )

            else
                codeStep (flush names state) input

        ( LineComment, '\n' :: rest ) ->
            ( { state | mode = Code, out = '\n' :: state.out }, rest )

        ( BlockComment depth, '{' :: '-' :: rest ) ->
            ( { state | mode = BlockComment (depth + 1), out = '-' :: '{' :: state.out }, rest )

        ( BlockComment depth, '-' :: '}' :: rest ) ->
            ( { state
                | mode =
                    if depth == 1 then
                        Code

                    else
                        BlockComment (depth - 1)
                , out = '}' :: '-' :: state.out
              }
            , rest
            )

        ( SingleString, _ ) ->
            literalStep [ '"' ] state input

        ( TripleString, _ ) ->
            literalStep [ '"', '"', '"' ] state input

        ( CharLiteral, _ ) ->
            literalStep [ '\'' ] state input

        ( _, c :: rest ) ->
            ( { state | out = c :: state.out }, rest )

        ( _, [] ) ->
            ( state, [] )


{-| In code, at a character that ends a name.
-}
codeStep : State -> List Char -> ( State, List Char )
codeStep state input =
    case input of
        '-' :: '-' :: rest ->
            ( { state | mode = LineComment, out = '-' :: '-' :: state.out }, rest )

        '{' :: '-' :: rest ->
            ( { state | mode = BlockComment 1, out = '-' :: '{' :: state.out }, rest )

        '"' :: '"' :: '"' :: rest ->
            ( { state | mode = TripleString, out = '"' :: '"' :: '"' :: state.out }, rest )

        '"' :: rest ->
            ( { state | mode = SingleString, out = '"' :: state.out }, rest )

        '\'' :: rest ->
            ( { state | mode = CharLiteral, out = '\'' :: state.out }, rest )

        c :: rest ->
            ( { state | out = c :: state.out }, rest )

        [] ->
            ( state, [] )


{-| Inside a literal, until the characters that end it. A backslash escapes the
next character.
-}
literalStep : List Char -> State -> List Char -> ( State, List Char )
literalStep end state input =
    case input of
        '\\' :: c :: rest ->
            ( { state | out = c :: '\\' :: state.out }, rest )

        c :: rest ->
            if List.take (List.length end) input == end then
                ( { state | mode = Code, out = end ++ state.out }, List.drop (List.length end) input )

            else
                ( { state | out = c :: state.out }, rest )

        [] ->
            ( state, [] )


{-| The end of a name: replaced when it is a qualified name to write by name,
or starts with one, as `Api.Scalar.defaultCodecs.codecId`, a field of a value.
-}
flush : Dict String String -> State -> State
flush names state =
    let
        text : String
        text =
            String.fromList (List.reverse state.word)
    in
    case qualifiedPrefix names (String.split "." text) of
        Just ( name, fields ) ->
            { state
                | word = []
                , out = List.reverse (String.toList (String.join "." (name :: fields))) ++ state.out
                , used = Set.insert name state.used
            }

        Nothing ->
            { state | word = [], out = state.word ++ state.out }


{-| The longest start of the parts of a name that is a qualified name to write
by name: that name, and the parts after it.
-}
qualifiedPrefix : Dict String String -> List String -> Maybe ( String, List String )
qualifiedPrefix names parts =
    List.range 2 (List.length parts)
        |> List.reverse
        |> List.filterMap
            (\count ->
                Dict.get (String.join "." (List.take count parts)) names
                    |> Maybe.map (\name -> ( name, List.drop count parts ))
            )
        |> List.head
