# Changelog

This fork starts from [dillonkearns/elm-graphql](https://github.com/dillonkearns/elm-graphql), at version 4.3.2 of the command and 5.0.12 of the library. It is not published, so its changes have no version number yet.

## Unreleased

You can switch from the original without changing your code. The library has the same functions and types, the command has the same options, and the generated modules expose the same names with the same types.

### Changed

#### The text of the generated code

The generator now writes the code with [elm-codegen](https://package.elm-lang.org/packages/mdgriffith/elm-codegen/latest/) ([#29](https://github.com/kioan000/elm-graphql/pull/29)). Names and types stay the same, but expect a large diff the first time you regenerate.

Each module now lists what it exposes, and starts with documentation of its fields and their argument types ([#42](https://github.com/kioan000/elm-graphql/pull/42)):

```elm
-- Before
module Swapi.ScalarCodecs exposing (..)

-- After
module Swapi.ScalarCodecs exposing (Id, PosixTime, codecs)
```

Some expressions look different but do the same thing:

```elm
-- Before
(Basics.identity >> Decode.nullable)

-- After
(\decoder -> decoder |> Decode.nullable)
```

The generated modules no longer import what they do not use. If you copy `ScalarCodecs.elm` to write your own codecs, you now have to add `import Json.Decode as Decode` yourself.

#### The command

- The command needs Node 24. It no longer uses elm-pages, and its only dependencies are `graphql` and `commander` ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#12](https://github.com/kioan000/elm-graphql/pull/12)).
- `--help` now describes each option, and the errors about wrong options are worded differently ([#12](https://github.com/kioan000/elm-graphql/pull/12)). If a script of yours reads those texts, check it.
- Schemas are read with `graphql` 17, up from 16 ([#18](https://github.com/kioan000/elm-graphql/pull/18)).

### Fixed

#### The command

- `--skip-validation` had no effect: the command checked the `--scalar-codecs` module anyway. It now skips the check ([#12](https://github.com/kioan000/elm-graphql/pull/12)).
- `--help` crashed with exit code 13 and called the command `elm-pages run Main` ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- When the server did not answer, the command printed elm-pages internals. It now says which URL it could not reach, or what the server answered ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- On Windows, the command failed at the elm-format step, because the backslash at the end of the output folder broke the path ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

#### Schemas whose generated code did not compile

A type named `_`, and names with a digit after the first underscores, became invalid Elm names ([#24](https://github.com/kioan000/elm-graphql/pull/24)). All the other names stay as they were.

| GraphQL name | Before        | Now              |
| ------------ | ------------- | ---------------- |
| type `_`     | `underscore_` | `Underscore_`    |
| type `__2d`  | `2d__`        | `Underscore2d__` |
| field `_1`   | `1_`          | `underscore1_`   |

A description with `{-` or `-}` in it opened or closed an Elm comment ([#27](https://github.com/kioan000/elm-graphql/pull/27)). The generator now writes the brace as an HTML entity, which the documentation still shows as a brace.

### Known problems

Two kinds of schema still give code that does not compile. The original has the same problems.

- Two names can become the same name in Elm, such as the types `B` and `B_`, or the fields `_a` and `a_` of one type.
- If no type implements an interface, its `Fragments` type has no type variable, but `fragments` uses it with one.

### Working on the repository

- The library, the command, the examples and the end-to-end tests are now separate Yarn workspaces ([#22](https://github.com/kioan000/elm-graphql/pull/22)). The Elm package is no longer at the root, so `elm publish` does not work from there.
- The tooling moved to Yarn 4 and TypeScript, with Prettier and a limit on the cognitive complexity of the Elm functions ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#13](https://github.com/kioan000/elm-graphql/pull/13), [#25](https://github.com/kioan000/elm-graphql/pull/25)). TypeScript is now 7.1 ([#52](https://github.com/kioan000/elm-graphql/pull/52)).
- `scripts/check-generated.ts` regenerates and compiles the code of the examples and the end-to-end tests, and fails if it differs from Git ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- `elm-graphql.onrender.com` no longer answers, so the examples use a Star Wars server that runs in the browser ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- CI no longer publishes to the Elm registry, npm or GitHub Pages ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
