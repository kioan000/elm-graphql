# Changelog

This fork starts from [dillonkearns/elm-graphql](https://github.com/dillonkearns/elm-graphql), at version 4.3.2 of the command and 5.0.12 of the library. It is not published, so its changes have no version number yet.

## If you use elm-graphql

You can switch from the original without changing your code. The library has the same functions and types, the command has the same options, and the generated modules expose the same names with the same types.

### Changed

#### Generated modules look different but expose the same API

Expect a large diff the first time you regenerate, even though names and types stay the same ([#29](https://github.com/kioan000/elm-graphql/pull/29)).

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

#### The command needs Node 24 and words its messages differently

`--help` now describes each option, and the errors about wrong options have a new wording ([#12](https://github.com/kioan000/elm-graphql/pull/12)). If a script of yours reads those texts, check it.

#### The command installs 2 packages instead of 21

It now depends only on `commander` and `graphql`, both at their latest major version ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#12](https://github.com/kioan000/elm-graphql/pull/12), [#18](https://github.com/kioan000/elm-graphql/pull/18)). On 27 December 2026 `npm audit` reported no vulnerabilities in them, and three moderate ones in the packages that the original installs.

The Elm library has the same dependencies as before, so your `elm.json` does not change.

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

An interface that no type implements had a `Fragments` type without a type variable, but `fragments` used it with one. The module of such an interface now contains only its fields ([#56](https://github.com/kioan000/elm-graphql/pull/56)).

### Known problems

As in the original, the code does not compile when two names of the schema become the same name in Elm. Examples are the types `B` and `B_`, or the fields `_a` and `a_` of one type.

## If you read or maintain the source

### Why the fork is built this way

#### Without elm-pages

The generator was an elm-pages script, although all it does is read a schema and write files. For that it carried 37 indirect Elm packages and a 1.5 MB bundle. It was also stuck on elm-pages 3.0.23, because later versions need the Lamdera compiler. A plain Elm program that talks to Node through ports does the same job, and the `--help` crash went away with elm-pages ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

#### Yarn 4 workspaces

A single `package.json` mixed the library, the command and the end-to-end tests, while the examples had three npm projects of their own. Now each part declares only what it uses, and there is one lockfile instead of four. The versions of the shared tools are written once, in the catalog of `.yarnrc.yml`. The layout is the one of [elm-toolkit](https://github.com/kioan000/elm-toolkit), so both repositories work the same way ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#22](https://github.com/kioan000/elm-graphql/pull/22)).

#### Node 24

Node 24 is a long-term support release, and elm-toolkit, whose packages build the command and the examples, requires it. It runs TypeScript directly, so the scripts of the repository need no build step. The command itself now uses what Node already has, such as `fetch`, instead of `graphql-request`, `glob` and `cross-spawn` ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#18](https://github.com/kioan000/elm-graphql/pull/18)).

### Generator and command

The code generator has been completely rewritten and now uses [elm-codegen](https://package.elm-lang.org/packages/mdgriffith/elm-codegen/latest/). Every module it writes is built from Elm values, while the original put together pieces of text ([#29](https://github.com/kioan000/elm-graphql/pull/29)).

- The calls to `elm/json` and to our Elm library go through the helpers in `workspaces/cli/codegen/Gen`. Run `yarn codegen:install` in `workspaces/cli` when the API of the library changes ([#33](https://github.com/kioan000/elm-graphql/pull/33)).
- `workspaces/cli/node` reads the options with `commander`, gets the schema and writes the files. The Elm program in `workspaces/cli/src` only turns the schema into code ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#12](https://github.com/kioan000/elm-graphql/pull/12)).

### Dependencies and security

The npm and Elm dependencies have been brought up to date, except those of the Elm library, whose `elm.json` is the same as in the original.

| Dependency   | Original | Fork   | Changed in                                               |
| ------------ | -------- | ------ | -------------------------------------------------------- |
| Elm compiler | 0.19.1   | 0.19.3 | ([#11](https://github.com/kioan000/elm-graphql/pull/11)) |
| elm-format   | 0.8.3    | 0.8.8  | ([#11](https://github.com/kioan000/elm-graphql/pull/11)) |
| TypeScript   | 5.8      | 7.1    | ([#52](https://github.com/kioan000/elm-graphql/pull/52)) |
| `graphql`    | 16       | 17     | ([#18](https://github.com/kioan000/elm-graphql/pull/18)) |

Dependabot has closed 488 security alerts, 29 of them critical. The original had 444 of these in its four `package-lock.json` files, which are gone ([#11](https://github.com/kioan000/elm-graphql/pull/11)). Another 28 were in `tar`, now forced to version 8.2.1 ([#15](https://github.com/kioan000/elm-graphql/pull/15), [#58](https://github.com/kioan000/elm-graphql/pull/58)). The last 16 came through `html-webpack-plugin`, which only the examples use: 8 in `domutils` and `css-what`, first fixed by forcing newer versions ([#55](https://github.com/kioan000/elm-graphql/pull/55)), and 8 in `html-minifier-terser`, which no release fixes. The examples now write their page with a small webpack plugin, and `html-webpack-plugin` is gone ([#58](https://github.com/kioan000/elm-graphql/pull/58)).

CodeQL also reported two problems in an old compiled page, which nothing used and is now deleted ([#16](https://github.com/kioan000/elm-graphql/pull/16)).

Dependabot now checks npm, Elm and the GitHub Actions every week, and opens a single pull request for the small updates of each ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#17](https://github.com/kioan000/elm-graphql/pull/17)).

### Cleanup

- Files that nothing used are gone, such as the elm-analyse configuration, an introspection result that had not been read since 2018 and the guides for moving from Elm 0.18 to 0.19 ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- So are the old entry point of the command and the tools `elm-live`, `elm-hot`, `elm-hot-loader` and `elm-tooling`. The Elm tools now come from npm ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- The library and the generator had two copies of the elm-review configuration and now share one ([#22](https://github.com/kioan000/elm-graphql/pull/22)).

### Repository and tooling

- The library, the command, the examples and the end-to-end tests each have a folder in `workspaces/` ([#22](https://github.com/kioan000/elm-graphql/pull/22)).
- The scripts are in TypeScript, and Prettier formats the files that are not Elm ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#13](https://github.com/kioan000/elm-graphql/pull/13)).
- elm-review now applies six default rules that the original had commented out: `NoUnused.Variables`, `NoUnused.Parameters`, `NoUnused.Patterns`, `NoUnused.CustomTypeConstructors`, `NoImportingEverything` and `NoInconsistentAliases` ([#11](https://github.com/kioan000/elm-graphql/pull/11)). It also limits the cognitive complexity of each function to 12 ([#25](https://github.com/kioan000/elm-graphql/pull/25)).
- Everything for publishing the Elm and npm packages is gone: the CI steps, the npm settings and the release notes. CI does not publish to GitHub Pages either ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

### Tests and examples

- `scripts/check-generated.ts` regenerates and compiles the code of the examples and the end-to-end tests, and fails if it differs from Git ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- `elm-graphql.onrender.com` no longer answers, so the examples use a Star Wars server that runs in the browser ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
