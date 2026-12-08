module ReviewConfig exposing (config)

{-| Do not rename the ReviewConfig module or the config function, because
`elm-review` will look for these.

To add packages that contain rules, add them to this review project using

    `elm install author/packagename`

when inside the directory containing this file.

-}

import CognitiveComplexity
import NoDebug.Log
import NoDebug.TodoOrToString
import NoExposingEverything
import NoImportingEverything
import NoInconsistentAliases
import NoMissingTypeAnnotation
import NoModuleOnExposedNames
import NoUnused.CustomTypeConstructorArgs
import NoUnused.CustomTypeConstructors
import NoUnused.Dependencies
import NoUnused.Exports
import NoUnused.Modules
import NoUnused.Parameters
import NoUnused.Patterns
import NoUnused.Variables
import Review.Rule exposing (Rule)


config : List Rule
config =
    -- The generator compiles the modules of workspaces/elm-api (see
    -- workspaces/cli/elm.json): their own project reviews them. elm-codegen
    -- writes the modules of codegen/Gen, and the generator uses a few of their
    -- functions.
    List.map (Review.Rule.ignoreErrorsForDirectories [ "../elm-api/src", "codegen/Gen" ]) rules


rules : List Rule
rules =
    [ CognitiveComplexity.rule 12
    , NoUnused.Modules.rule
    , NoUnused.Exports.rule
    , NoUnused.Dependencies.rule
    , NoUnused.CustomTypeConstructorArgs.rule
    , NoUnused.Variables.rule
    , NoUnused.CustomTypeConstructors.rule []
        -- Test types imitate generated enums, with constructors that no test uses.
        |> Review.Rule.ignoreErrorsForDirectories [ "tests" ]
    , NoUnused.Parameters.rule
    , NoUnused.Patterns.rule
    , NoDebug.Log.rule
    , NoDebug.TodoOrToString.rule
        |> Review.Rule.ignoreErrorsForDirectories [ "tests" ]
    , NoExposingEverything.rule
    , NoImportingEverything.rule []
    , NoMissingTypeAnnotation.rule
    , NoInconsistentAliases.config
        [ ( "Html.Attributes", "Attr" )
        , ( "Json.Decode", "Decode" )
        , ( "Json.Encode", "Encode" )
        ]
        |> NoInconsistentAliases.noMissingAliases
        |> NoInconsistentAliases.rule
    , NoModuleOnExposedNames.rule
    ]
