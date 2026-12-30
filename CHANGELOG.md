# Changelog

This fork starts from [dillonkearns/elm-graphql](https://github.com/dillonkearns/elm-graphql), at version 4.3.2 of the command and 5.0.12 of the library. The versions below are those of the npm package of the command, `@kioan000/elm-graphql`, which starts again from 1.0.0. The Elm package keeps the name and the version of the original, `dillonkearns/elm-graphql` 5.0.12.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). A version with a hyphen, such as `1.0.0-alpha.1`, is a pre-release. `yarn release <version>` turns the Unreleased section into the section of that version.

## [Unreleased]

Compared with the original: version 4.3.2 of the command `@dillonkearns/elm-graphql`, and 5.0.12 of the Elm package. [Switch from dillonkearns/elm-graphql](docs/how-to/switch-from-the-original.md) gives the steps.

### Breaking changes

- Input objects with `@oneOf` are custom types with one constructor for each field, instead of records. `--one-of-as-records` keeps the records ([#47](https://github.com/kioan000/elm-graphql/pull/47), [guide](docs/reference/schema-in-elm.md#input-objects-with-oneof)).
- An input object that contains itself only through a `@oneOf` input object is a plain record, without its `Raw` wrapper ([#47](https://github.com/kioan000/elm-graphql/pull/47)).
- An input object named after the constructor of a `@oneOf` field can no longer be built with its values in order, and its wrapper gets an underscore at the end when it contains itself ([#47](https://github.com/kioan000/elm-graphql/pull/47), [guide](docs/reference/names.md#constructors-of-oneof-input-objects)).
- With a URL, the command asks the server for `isOneOf`, and a server that does not know `@oneOf` rejects the query. `--one-of-as-records` does not ask for it ([#47](https://github.com/kioan000/elm-graphql/pull/47)).
- The command needs Node 24, instead of Node 10.12 ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- The npm package of the command is `@kioan000/elm-graphql`, installed from the archive of a release. The command is still `elm-graphql`, and the Elm package keeps its name ([#59](https://github.com/kioan000/elm-graphql/pull/59)).

### Added

- The command stops, and names the fields, when two `@oneOf` fields would get the same constructor ([#47](https://github.com/kioan000/elm-graphql/pull/47)).
- `--help` describes each option ([#12](https://github.com/kioan000/elm-graphql/pull/12)).
- A guide in [`docs/`](docs/README.md): a tutorial, how-to guides, references and explanations. A check compiles its Elm code.
- Each release on GitHub has the archive of the command, and `yarn release` prepares one ([#59](https://github.com/kioan000/elm-graphql/pull/59)).

### Changed

- The generated modules look different but expose the same names and types: they list what they expose, start with the documentation of their fields, no longer import what they do not use, and name the fork in their header ([#29](https://github.com/kioan000/elm-graphql/pull/29), [#42](https://github.com/kioan000/elm-graphql/pull/42), [#59](https://github.com/kioan000/elm-graphql/pull/59)).
- A copy of `ScalarCodecs.elm` for your own codecs needs `import Json.Decode`, which the generated module no longer has ([#29](https://github.com/kioan000/elm-graphql/pull/29)).
- `--help` and the errors about wrong options have a new wording ([#12](https://github.com/kioan000/elm-graphql/pull/12)).
- The command depends on 2 npm packages instead of 21, `commander` and `graphql` ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#12](https://github.com/kioan000/elm-graphql/pull/12), [#18](https://github.com/kioan000/elm-graphql/pull/18)).
- The generator is a plain Elm program that writes the code with elm-codegen, instead of an elm-pages script that put text together ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#29](https://github.com/kioan000/elm-graphql/pull/29)).
- Elm 0.19.3, elm-format 0.8.8, TypeScript 7.1 and `graphql` 17 ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#18](https://github.com/kioan000/elm-graphql/pull/18), [#52](https://github.com/kioan000/elm-graphql/pull/52)).
- The repository is a Yarn 4 workspace, its scripts are in TypeScript, and elm-review applies six more rules and a limit on cognitive complexity ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#13](https://github.com/kioan000/elm-graphql/pull/13), [#22](https://github.com/kioan000/elm-graphql/pull/22), [#25](https://github.com/kioan000/elm-graphql/pull/25)). [Development](docs/development.md) explains why.
- The examples use a Star Wars server that runs in the browser, since `elm-graphql.onrender.com` no longer answers ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

### Fixed

- `--skip-validation` now skips the check of the codecs ([#12](https://github.com/kioan000/elm-graphql/pull/12)).
- `--help` no longer crashes ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- When the server does not answer, the command says which URL it could not reach, or what the server answered ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- On Windows, the command no longer fails at the elm-format step ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- A type named `_`, and a name with a digit after its leading underscores, give valid Elm names ([#24](https://github.com/kioan000/elm-graphql/pull/24), [guide](docs/reference/names.md)).
- A description with `{-` or `-}` no longer breaks the generated code ([#27](https://github.com/kioan000/elm-graphql/pull/27)).
- The module of an interface that no type implements compiles ([#56](https://github.com/kioan000/elm-graphql/pull/56)).

### Removed

- elm-pages, `elm-live`, `elm-hot`, `elm-hot-loader`, `elm-tooling` and the files that nothing used ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- `html-webpack-plugin` from the examples ([#58](https://github.com/kioan000/elm-graphql/pull/58)).
- The FAQ, whose answers are now in the guide.

### Security

- Dependabot closed 488 security alerts, 29 of them critical, most of them in the four `package-lock.json` files of the original ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#15](https://github.com/kioan000/elm-graphql/pull/15), [#55](https://github.com/kioan000/elm-graphql/pull/55), [#58](https://github.com/kioan000/elm-graphql/pull/58)).
- An old compiled page with two problems found by CodeQL is gone ([#16](https://github.com/kioan000/elm-graphql/pull/16)).

### Known problems

- As in the original, the code does not compile when two names of the schema become the same name in Elm, such as the types `B` and `B_` ([guide](docs/reference/names.md#names-that-clash)).

[Unreleased]: https://github.com/kioan000/elm-graphql/commits/HEAD
