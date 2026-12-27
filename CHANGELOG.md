# Changelog

What changed in this fork for the people who use the command `elm-graphql` or the Elm library, compared with the original [dillonkearns/elm-graphql](https://github.com/dillonkearns/elm-graphql). The fork starts from version 4.3.2 of the command and 5.0.12 of the library.

The fork is not published, so its changes have no version number. They are all under "Unreleased".

## Unreleased

You can switch from the original without changing your code: the library exposes the same functions and types, the command has the same options, and the generated modules expose the same names with the same types.

### Changed

#### The text of the generated code

The generator now writes the code with [elm-codegen](https://package.elm-lang.org/packages/mdgriffith/elm-codegen/latest/) ([#29](https://github.com/kioan000/elm-graphql/pull/29)). The first time you generate your code again, expect a large diff:

- **Modules list what they expose.** The names are the same as with `exposing (..)`:

  ```elm
  -- Before
  module Swapi.ScalarCodecs exposing (..)

  -- After
  module Swapi.ScalarCodecs exposing (Id, PosixTime, codecs)
  ```

- **Modules have documentation**, which lists the fields with the types of their arguments ([#42](https://github.com/kioan000/elm-graphql/pull/42)).
- **Unused imports are gone.** If you copy `ScalarCodecs.elm` as a start for your own codecs, add `import Json.Decode as Decode` yourself: the file no longer has it.
- **Some expressions are written in another way**, with the same result:

  ```elm
  -- Before
  (Basics.identity >> Decode.nullable)

  -- After
  (\decoder -> decoder |> Decode.nullable)
  ```

#### The command

- **It needs Node 24** and runs without elm-pages. It depends on two packages, `graphql` and `commander` ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#12](https://github.com/kioan000/elm-graphql/pull/12)).
- **`--help` describes each option**, and the errors about wrong options have another wording ([#12](https://github.com/kioan000/elm-graphql/pull/12)). A script that reads those texts may need a change.
- **It reads schemas with `graphql` 17**, instead of 16 ([#18](https://github.com/kioan000/elm-graphql/pull/18)).

### Fixed

#### The command

- `--skip-validation` skips the check of the module of `--scalar-codecs`. Before, the command always made the check ([#12](https://github.com/kioan000/elm-graphql/pull/12)).
- `--help` no longer crashes with exit code 13, and names the command `elm-graphql` instead of `elm-pages run Main` ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- A server that does not answer, or answers with an error, gives a message about the server. Before, it printed internals of elm-pages ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- On Windows, elm-format gets the right path of the output folder. Before, the backslash at its end broke the path, and the command failed ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

#### Schemas whose generated code did not compile

- **Names that start with an underscore and a digit, and a type named `_`** ([#24](https://github.com/kioan000/elm-graphql/pull/24)). No other name changes.

  | GraphQL name | Before        | Now              |
  | ------------ | ------------- | ---------------- |
  | type `_`     | `underscore_` | `Underscore_`    |
  | type `__2d`  | `2d__`        | `Underscore2d__` |
  | field `_1`   | `1_`          | `underscore1_`   |

- **Descriptions that contain `{-` or `-}`**, which start and end a comment in Elm ([#27](https://github.com/kioan000/elm-graphql/pull/27)). The brace becomes an HTML entity in the documentation comment, and still shows as a brace.

### Known problems

These schemas give code that does not compile, as with the original:

- **Two names that become the same in Elm**, such as the types `B` and `B_`, or the fields `_a` and `a_` of the same type.
- **An interface that no type implements.** Its type `Fragments` has no type variable, and `fragments` gives it one.

### For those who work on the repository

- The repository is split into Yarn workspaces: the library, the command, the examples and the end-to-end tests ([#22](https://github.com/kioan000/elm-graphql/pull/22)). The Elm package is no longer at the root, so `elm publish` does not work from there.
- The tooling moved to Yarn 4 and TypeScript, with Prettier and a limit on the cognitive complexity of the Elm functions ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#13](https://github.com/kioan000/elm-graphql/pull/13), [#25](https://github.com/kioan000/elm-graphql/pull/25)). TypeScript is now 7.1 ([#52](https://github.com/kioan000/elm-graphql/pull/52)).
- `scripts/check-generated.ts` generates the code of the examples and of the end-to-end tests again, compiles it, and fails when it differs from Git ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- The examples run with a Star Wars server in the browser, since `elm-graphql.onrender.com` no longer answers ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- CI no longer publishes to the Elm registry, npm or GitHub Pages ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
