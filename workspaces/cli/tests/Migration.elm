module Migration exposing (expectSameFiles, expectSameProgram)

{-| What the tests of the move to elm-codegen check: the old and the new
generator write the same program for the same input. `ElmApi.Compare` says what
"the same" means: the same module, names, types, documentation and code, whatever
the formatting, the imports and the names of local variables.

They check the imports apart: the new code imports the modules with the same
aliases, and writes by name what the old one exposed, exposing only what it
uses.

-}

import ElmApi.Compare as Compare
import Expect exposing (Expectation)
import Regex exposing (Regex)


{-| Passes when the two texts are the same program. Otherwise the failure names
the declaration and the smallest part of the code that differs.
-}
expectSameProgram : String -> String -> Expectation
expectSameProgram old new =
    case Compare.sameModule options old new |> Result.andThen (\() -> sameImports old new) of
        Ok () ->
            Expect.pass

        Err difference ->
            Expect.fail difference


{-| Passes when the two sets of generated files are the same programs, module by
module, written at the same paths. Otherwise the failure lists every difference.
-}
expectSameFiles : List ( List String, String ) -> List ( List String, String ) -> Expectation
expectSameFiles old new =
    case pathDifferences old new ++ Compare.sameFiles options (List.map Tuple.second old) (List.map Tuple.second new) ++ importDifferences old new of
        [] ->
            Expect.pass

        differences ->
            Expect.fail (String.join "\n\n" differences)


{-| The paths that one generator writes and the other does not. The comparison
of the programs pairs the modules by the name in their text, and would not see a
file written at the wrong path, or twice.
-}
pathDifferences : List ( List String, String ) -> List ( List String, String ) -> List String
pathDifferences old new =
    let
        oldPaths : List (List String)
        oldPaths =
            List.map Tuple.first old

        newPaths : List (List String)
        newPaths =
            List.map Tuple.first new
    in
    List.map (\path -> "The new generator does not write " ++ String.join "." path ++ ".") (removeEach newPaths oldPaths)
        ++ List.map (\path -> "The new generator writes " ++ String.join "." path ++ ", which the old one did not.") (removeEach oldPaths newPaths)


{-| The items of the second list once each item of the first is removed from it,
one for one: what is left of a path written twice stays.
-}
removeEach : List a -> List a -> List a
removeEach toRemove items =
    List.foldl removeOne items toRemove


removeOne : a -> List a -> List a
removeOne item items =
    case items of
        [] ->
            []

        first :: rest ->
            if first == item then
                rest

            else
                first :: removeOne item rest


{-| The differences in the imports of the files of the same module.
-}
importDifferences : List ( List String, String ) -> List ( List String, String ) -> List String
importDifferences old new =
    new
        |> List.filterMap
            (\( moduleName, newText ) ->
                old
                    |> List.filter (Tuple.first >> (==) moduleName)
                    |> List.head
                    |> Maybe.andThen
                        (\( _, oldText ) ->
                            case sameImports oldText newText of
                                Ok () ->
                                    Nothing

                                Err difference ->
                                    Just (String.join "." moduleName ++ ": " ++ difference)
                        )
            )


{-| An import, as a line of the text writes it.
-}
type alias Import =
    { moduleName : String
    , alias : Maybe String
    , exposing_ : List String
    }


imports : String -> List Import
imports text =
    text
        |> String.lines
        |> List.filterMap (String.words >> importOf)


importOf : List String -> Maybe Import
importOf words =
    case words of
        "import" :: moduleName :: rest ->
            Just (importRest { moduleName = moduleName, alias = Nothing, exposing_ = [] } rest)

        _ ->
            Nothing


importRest : Import -> List String -> Import
importRest import_ words =
    case words of
        "as" :: alias :: rest ->
            importRest { import_ | alias = Just alias } rest

        "exposing" :: rest ->
            { import_ | exposing_ = rest |> String.join " " |> String.filter (\c -> c /= '(' && c /= ')') |> exposedItems }

        _ ->
            import_


{-| `(Decoder, OptionalArgument(..))` as `Decoder` and `OptionalArgument(..)`.
-}
exposedItems : String -> List String
exposedItems text =
    text
        |> String.replace ".." "(..)"
        |> String.split ","
        |> List.map String.trim
        |> List.filter ((/=) "")


{-| The names that an exposed item gives: a type, and its constructors when it
exposes them, from the custom types of the library.
-}
exposedNames : String -> List String
exposedNames item =
    case String.split "(..)" item of
        [ name, "" ] ->
            name
                :: (libraryTypes
                        |> List.concatMap Tuple.second
                        |> List.filter (Tuple.first >> (==) name)
                        |> List.concatMap Tuple.second
                   )

        _ ->
            [ item ]


sameImports : String -> String -> Result String ()
sameImports old new =
    let
        oldImports : List Import
        oldImports =
            imports old

        code : String
        code =
            new |> String.lines |> List.filter (String.startsWith "import " >> not) |> String.join "\n"

        problems : List String
        problems =
            List.concatMap (newImportProblems oldImports code) (imports new)
                ++ List.concatMap (qualifiedProblems code) oldImports
    in
    case problems of
        [] ->
            Ok ()

        _ ->
            Err (String.join "\n" problems)


newImportProblems : List Import -> String -> Import -> List String
newImportProblems oldImports code import_ =
    let
        old : Import
        old =
            oldImports
                |> List.filter (.moduleName >> (==) import_.moduleName)
                |> List.head
                |> Maybe.withDefault { moduleName = import_.moduleName, alias = Nothing, exposing_ = [] }
    in
    [ if import_.alias == old.alias then
        []

      else
        [ "The import of " ++ import_.moduleName ++ " has the alias " ++ aliasText import_.alias ++ " instead of " ++ aliasText old.alias ++ "." ]
    , import_.exposing_
        |> List.filter (\item -> not (List.member item old.exposing_ || List.member (item ++ "(..)") old.exposing_))
        |> List.map (\item -> "The import of " ++ import_.moduleName ++ " exposes " ++ item ++ ", which the old one did not.")
    , import_.exposing_
        |> List.filter (\item -> not (List.any (\name -> Regex.contains (word name) code) (exposedNames item)))
        |> List.map (\item -> "The import of " ++ import_.moduleName ++ " exposes " ++ item ++ ", which the code does not use.")
    ]
        |> List.concat


{-| What the old code wrote by name, the new one does not write with its
module; and a module with an alias is written with its alias.
-}
qualifiedProblems : String -> Import -> List String
qualifiedProblems code old =
    let
        qualifiers : List String
        qualifiers =
            old.moduleName :: (old.alias |> Maybe.map List.singleton |> Maybe.withDefault [])
    in
    (old.exposing_
        |> List.concatMap exposedNames
        |> List.concatMap (\name -> List.map (\qualifier -> qualifier ++ "." ++ name) qualifiers)
        |> List.filter (\qualified -> Regex.contains (word qualified) code)
        |> List.map (\qualified -> "The code writes " ++ qualified ++ ", which the old one wrote by name.")
    )
        ++ (case old.alias of
                Just alias ->
                    if Regex.contains (inFull old.moduleName) code then
                        [ "The code writes " ++ old.moduleName ++ " in full, instead of its alias " ++ alias ++ "." ]

                    else
                        []

                Nothing ->
                    []
           )


{-| A regular expression for a name that is not a part of a longer one. A dot in
the name matches only a dot.
-}
word : String -> Regex
word name =
    Regex.fromString ("(^|[^A-Za-z0-9_.])" ++ String.replace "." "\\." name ++ "(?![A-Za-z0-9_])")
        |> Maybe.withDefault Regex.never


{-| Both texts come straight from a generator, without elm-format, so the
documentation of their declarations must match too. The documentation of the
module is a difference on purpose: elm-codegen writes one, with the `@docs` of
what the module exposes, and the old generator wrote none. The custom types of
the library tell the constructors that the generated code can use by name.
-}
options : Compare.Options
options =
    { knownTypes = libraryTypes
    , documentation = Compare.IgnoreModuleDocumentation
    }


libraryTypes : List ( List String, List ( String, List String ) )
libraryTypes =
    [ ( [ "Graphql", "OptionalArgument" ], [ ( "OptionalArgument", [ "Present", "Absent", "Null" ] ) ] ) ]


{-| A module written in full before a name, such as `Json.Decode.string`.
-}
inFull : String -> Regex
inFull moduleName =
    Regex.fromString ("(^|[^A-Za-z0-9_.])" ++ String.replace "." "\\." moduleName ++ "\\.[A-Za-z]")
        |> Maybe.withDefault Regex.never


aliasText : Maybe String -> String
aliasText alias =
    alias |> Maybe.withDefault "no alias"
