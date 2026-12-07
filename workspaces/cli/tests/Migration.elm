module Migration exposing (expectSameProgram)

{-| What the tests of the move to elm-codegen check: the old and the new
generator write the same program for the same input. `ElmApi.Compare` says what
"the same" means: the same module, names, types, documentation and code, whatever
the formatting, the imports and the names of local variables.
-}

import ElmApi.Compare as Compare
import Expect exposing (Expectation)


{-| Passes when the two texts are the same program. Otherwise the failure names
the declaration and the smallest part of the code that differs.
-}
expectSameProgram : String -> String -> Expectation
expectSameProgram old new =
    case Compare.sameModule options old new of
        Ok () ->
            Expect.pass

        Err difference ->
            Expect.fail difference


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
