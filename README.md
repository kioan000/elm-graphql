# elm-graphql

[![CI](https://github.com/kioan000/elm-graphql/actions/workflows/ci.yml/badge.svg)](https://github.com/kioan000/elm-graphql/actions/workflows/ci.yml)

A fork of [dillonkearns/elm-graphql](https://github.com/dillonkearns/elm-graphql):
an Elm library for type-safe GraphQL, and a command that generates the Elm code
for a GraphQL schema. To learn how to use them, read
[the README of the library](workspaces/elm-library/README.md).

## Install

A project that uses elm-graphql needs two packages:

| Package                                                               | What it is                                                           | Where it comes from                                                                |
| --------------------------------------------------------------------- | -------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| [`dillonkearns/elm-graphql`](workspaces/elm-library/README.md) 5.0.12 | The Elm library that your program and the generated code import      | package.elm-lang.org, as the original published it                                 |
| [`@kioan000/elm-graphql`](workspaces/cli/README.md)                   | The `elm-graphql` command, which generates the Elm code for a schema | An archive that you make from this repository: the fork is not on the npm registry |

1. In your Elm project, add the Elm packages, and elm and elm-format as dev
   dependencies. The command formats the code it writes with elm-format, and
   compiles the module of `--scalar-codecs` with elm to check it.

   ```sh
   elm install dillonkearns/elm-graphql
   elm install elm/json
   npm install --save-dev elm elm-format
   ```

2. Make the archive of the command. This needs Node 24, which comes with
   Corepack.

   ```sh
   git clone https://github.com/kioan000/elm-graphql.git
   cd elm-graphql
   corepack enable
   yarn install
   yarn workspace @kioan000/elm-graphql pack --out elm-graphql.tgz
   ```

3. Back in your project, install the archive as a dev dependency and generate
   the code:

   ```sh
   npm install --save-dev /path/to/elm-graphql/workspaces/cli/elm-graphql.tgz
   npx elm-graphql https://example.com/graphql --base StarWars --output src
   ```

npm writes the path of the archive in your `package.json`, so the rest of the
project needs the archive at the same path: [the README of the
command](workspaces/cli/README.md#install) suggests where to keep it.
[The README of the library](workspaces/elm-library/README.md) explains how to
write queries with the generated code.

## About this fork

The original is less and less maintained. This fork keeps its public API: the
Elm package, the code the generator writes and the options of the command line
stay the same, so a project can switch to it without changing its code, apart
from the breaking changes in [the changelog](CHANGELOG.md). Git holds the code that
the generator writes for every example, and a test fails when that code
changes.

The tooling follows [elm-toolkit](https://github.com/kioan000/elm-toolkit):
Yarn 4 with workspaces, Node 24, TypeScript, and a generator without elm-pages.
The code that comes from the original keeps the notice of its author, in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## What the repository contains

The repository is a Yarn workspace. Each folder in `workspaces/` has its own
`package.json`, with its dependencies and its scripts.

| Folder                                             | What it is                                                                                                                                                                                                                                 |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [`workspaces/elm-library`](workspaces/elm-library) | The Elm package `dillonkearns/elm-graphql`: the modules that the generated code and your program use. `src/` holds the package and `tests/` its tests. [Its README](workspaces/elm-library/README.md) is the documentation of the package. |
| [`workspaces/cli`](workspaces/cli)                 | The `elm-graphql` command, the npm package `@kioan000/elm-graphql`. It reads a GraphQL schema and writes the Elm code for it. See [its README](workspaces/cli/README.md).                                                                  |
| [`workspaces/examples`](workspaces/examples)       | Programs that use the generated code, served with webpack, and a Star Wars server that runs in the browser. See [its README](workspaces/examples/README.md).                                                                               |
| [`workspaces/end-to-end`](workspaces/end-to-end)   | Code generated from schemas with unusual names and edge cases, and the programs that compile it. They check that the generated code compiles and normalizes the names as expected. See [its README](workspaces/end-to-end/README.md).      |
| [`scripts`](scripts)                               | Scripts for the whole repository, in TypeScript, which Node runs directly. `check-generated.ts` compares the generated code with Git; `tools.ts` gives every script the Elm tools of the repository.                                       |
| [`review`](review)                                 | The elm-review configuration, the same for the library and for the generator.                                                                                                                                                              |
| [`docs`](docs)                                     | The FAQ, the introspection query, and the guides to report a problem with the generated code.                                                                                                                                              |

## Development

You need Node 24 and corepack, which comes with Node. Run `corepack enable` once,
then `yarn install` in the repository. The Elm tools are npm packages of the
repository: elm 0.19.3, elm-format, elm-test and elm-review.

Run these commands from the root of the repository:

| Command                   | What it does                                                                                                              |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `yarn test`               | Checks the TypeScript, runs the tests of every workspace, then `check-generated` (below)                                  |
| `yarn build`              | Builds the command into `workspaces/cli/dist/`                                                                            |
| `yarn examples`           | Serves the examples on http://localhost:8090, with hot reloading                                                          |
| `yarn examples:build`     | Builds the examples into `workspaces/examples/dist/`                                                                      |
| `yarn elm-review`         | Runs elm-review on the library and on the generator                                                                       |
| `yarn format:check`       | Checks that the Elm code is formatted                                                                                     |
| `yarn prettier --write .` | Formats the TypeScript, the Markdown and the other files that are not Elm, as [`.prettierrc.json`](.prettierrc.json) says |
| `yarn gen:starwars`       | Generates the code of the Star Wars examples again                                                                        |
| `yarn gen:github`         | Generates the code of the GitHub examples again                                                                           |
| `yarn reproduce-error`    | Generates code from `workspaces/cli/reproducing-issues/schema.graphql`                                                    |
| `yarn release <version>`  | Sets the version of the command, dates its section in the changelog, and packs it into `archives/`                        |

To run a command in one workspace only, use `yarn workspace <name> run <script>`.
For example, `yarn workspace @kioan000/elm-graphql run test:cli` builds the
command and runs its tests, and `yarn workspace elm-library run test:watch` runs
the tests of the library on every change.

The code that the generator writes is part of the public API, so the repository
keeps it in Git, in `workspaces/examples/src` and `workspaces/end-to-end`.
[`scripts/check-generated.ts`](scripts/check-generated.ts) builds the generator,
generates all of that code again, compiles it, and fails when it differs from
Git. When a change to the generator changes that code on purpose, commit the new
generated code with it.

The tests of the command check its options from the outside: which ones it
accepts, the files it writes, and that it fails with exit code 1, naming the
problem, on wrong arguments. They do not compare the wording of `--help` or of
the errors.

## License

[BSD 3-Clause](LICENSE). The code that comes from the original elm-graphql keeps
its own notice, in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
