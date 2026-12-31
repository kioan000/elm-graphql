# Contributing

How to work on this repository: the Elm package, the command, the examples and
the documentation in [`docs/`](docs/README.md).

## Set up

You need Node 24, and Git. Corepack comes with Node 24 and turns on the Yarn
version of the repository:

```sh
git clone https://github.com/kioan000/elm-graphql.git
cd elm-graphql
corepack enable
yarn install
```

The Elm tools are npm packages of the repository: elm 0.19.3, elm-format,
elm-test and elm-review. The scripts put them first on the `PATH`, so the
versions installed on your machine do not matter.

## What the repository contains

The repository is a Yarn workspace. Each folder in `workspaces/` has its own
`package.json`, with its dependencies and its scripts.

| Folder                                             | What it is                                                                                                                                          |
| -------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`workspaces/elm-library`](workspaces/elm-library) | The Elm package `dillonkearns/elm-graphql`: `src/` holds the modules that the generated code and your program use, and `tests/` their tests.        |
| [`workspaces/cli`](workspaces/cli)                 | The command, the npm package `@kioan000/elm-graphql`. [Its README](workspaces/cli/README.md) explains how it is built.                              |
| [`workspaces/examples`](workspaces/examples)       | Programs that use the generated code, and a Star Wars server that runs in the browser. See [its README](workspaces/examples/README.md).             |
| [`workspaces/end-to-end`](workspaces/end-to-end)   | Code generated from schemas with unusual names and edge cases, and the programs that compile it. See [its README](workspaces/end-to-end/README.md). |
| [`scripts`](scripts)                               | Scripts for the whole repository, in TypeScript, which Node runs directly.                                                                          |
| [`review`](review)                                 | The elm-review configuration, shared by the library and the generator.                                                                              |
| [`docs`](docs)                                     | The documentation, and the introspection query.                                                                                                     |

## Commands

Run these commands from the root of the repository:

| Command                   | What it does                                                                                                              |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `yarn test`               | Checks the TypeScript, runs the tests of every workspace, then `check-generated` and `check-docs`                         |
| `yarn build`              | Builds the command into `workspaces/cli/dist/`                                                                            |
| `yarn examples`           | Serves the examples on http://localhost:8090, with hot reloading                                                          |
| `yarn examples:build`     | Builds the examples into `workspaces/examples/dist/`                                                                      |
| `yarn elm-review`         | Runs elm-review on the library and on the generator                                                                       |
| `yarn format:check`       | Checks that the Elm code is formatted                                                                                     |
| `yarn prettier --write .` | Formats the TypeScript, the Markdown and the other files that are not Elm, as [`.prettierrc.json`](.prettierrc.json) says |
| `yarn check-docs`         | Compiles the Elm code of the documentation (below)                                                                        |
| `yarn gen:starwars`       | Generates the code of the Star Wars examples again                                                                        |
| `yarn gen:github`         | Generates the code of the GitHub examples again                                                                           |
| `yarn reproduce-error`    | Generates code from `workspaces/cli/reproducing-issues/schema.graphql`                                                    |
| `yarn release <version>`  | Prepares a release (below)                                                                                                |

To run a command in one workspace only, use `yarn workspace <name> run <script>`.
For example, `yarn workspace @kioan000/elm-graphql run test:cli` builds the
command and runs its tests, and `yarn workspace elm-library run test:watch` runs
the tests of the library on every change.

## The generated code is in Git

The code that the generator writes is part of the public API, so the repository
keeps it in Git, in `workspaces/examples/src` and `workspaces/end-to-end`.
[`scripts/check-generated.ts`](scripts/check-generated.ts) builds the
generator, generates all of that code again, compiles it, and fails when it
differs from Git. When a change to the generator changes that code on purpose,
commit the new generated code with it.

The tests of the command, in `workspaces/cli/cli-tests`, check its options from
the outside: which ones it accepts, the files it writes, and that it fails with
exit code 1, naming the problem, on wrong arguments. They do not compare the
wording of `--help` or of the errors.

## The documentation is checked

[`scripts/check-docs.ts`](scripts/check-docs.ts) checks the pages of `docs/`:

- Every ` ```elm ` block compiles. A block that starts with `module` compiles as
  it is. Any other block is a list of declarations with their imports, and the
  script adds a module line above it.
- ` ```elm continued ` adds the block to the module of the block before it,
  for the steps of a procedure. ` ```elm skip ` leaves a block out, such as code
  for an older version.
- The Elm blocks after a ` ```graphql schema ` block compile against the code
  that the command generates from that schema, with the base `Api`. Options of
  the command can follow, as in ` ```graphql schema --base=Countries `. The
  other blocks compile against the generated code of the examples.
- Every Elm block is formatted as elm-format writes it.
- The options in the table of [the command](docs/reference/command.md) are the
  options of the command, as commander defines them in
  `workspaces/cli/node/program.ts`.
- `docs/README.md` is the only page at the top of `docs/`, and every other page
  ends with `[Back to the documentation](…)`, the link to it.

The script reports each problem at its line in the Markdown file. The words
after the language of a fence do not show on GitHub, which reads only the
first one.

The documentation follows the [Diátaxis](https://diataxis.fr/) split, with one
folder for each kind of page: `tutorials/`, `how-to/`, `reference/` and
`explanation/`. `docs/README.md`, the index, is the only page at the top of
`docs/`. A how-to guide has a goal, what you need before you start, numbered
steps, the result, and what to do when something goes wrong. Every part of the
GraphQL specification gets a section in
[The schema in Elm](docs/reference/schema-in-elm.md), and none gets a page of
its own.

## How the command is built

[The README of the command](workspaces/cli/README.md#how-it-works) explains
its two parts: the TypeScript in `node/`, which reads the options with
commander, gets the schema and writes the files, and the Elm program in
`src/`, which writes the code with
[elm-codegen](https://package.elm-lang.org/packages/mdgriffith/elm-codegen/latest/).

## Why the repository is built this way

### Without elm-pages

The generator was an elm-pages script, with 37 indirect Elm packages and a 1.5
MB bundle, stuck on elm-pages 3.0.23 because later versions need the Lamdera
compiler. A plain Elm program that talks to Node through ports does the same
job.

### Yarn 4 workspaces

Each part declares only what it uses, and there is one lockfile. The versions
of the shared tools are written once, in the catalog of
[`.yarnrc.yml`](.yarnrc.yml). The layout is the one of
[elm-toolkit](https://github.com/kioan000/elm-toolkit).

### Node 24

Node 24 is a long-term support release, and elm-toolkit requires it. It runs
TypeScript directly, so the scripts need no build step. The command uses what
Node has, such as `fetch`, and depends only on `commander` and `graphql`.

## Release

The command is not on the npm registry. Each release on GitHub carries its
archive, which projects install by URL.

1. When the changes for a release are on master, prepare it on a branch:

   ```sh
   yarn release 1.0.0-alpha.2
   ```

   The script sets the version in `workspaces/cli/package.json`, turns the
   Unreleased section of the changelog into the section of the version, points
   the URLs of the archive in the documentation at the release, and packs the
   archive into `archives/`. It commits nothing.

2. Read the changes with `git diff`, commit them, and merge the pull request.

3. Tag the merge commit and push the tag:

   ```sh
   git tag v1.0.0-alpha.2
   git push origin v1.0.0-alpha.2
   ```

   [The release workflow](.github/workflows/release.yml) runs the checks,
   packs the command and publishes the release with the archive. A version
   with a hyphen is a pre-release.
