# elm-graphql

[![CI](https://github.com/kioan000/elm-graphql/actions/workflows/ci.yml/badge.svg)](https://github.com/kioan000/elm-graphql/actions/workflows/ci.yml)

A fork of [dillonkearns/elm-graphql](https://github.com/dillonkearns/elm-graphql):
an Elm library for type-safe GraphQL, and a command that generates the Elm code
for a GraphQL schema. You write queries as Elm values, and the compiler checks
them against the schema.

[The documentation](docs/README.md) starts with a tutorial,
[Your first query](docs/tutorials/your-first-query.md), and has a page for each task.

## Install

A project that uses elm-graphql needs two packages:

| Package                                                               | What it is                                                           | Where it comes from                                                                                                             |
| --------------------------------------------------------------------- | -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| [`dillonkearns/elm-graphql`](workspaces/elm-library/README.md) 5.0.12 | The Elm library that your program and the generated code import      | package.elm-lang.org, as the original published it                                                                              |
| [`@kioan000/elm-graphql`](workspaces/cli/README.md)                   | The `elm-graphql` command, which generates the Elm code for a schema | An archive attached to each [release](https://github.com/kioan000/elm-graphql/releases): the command is not on the npm registry |

In your Elm project, add the Elm packages, then the command by the URL of its
archive, with elm and elm-format as dev dependencies:

```sh
elm install dillonkearns/elm-graphql
elm install elm/json
npm install --save-dev https://github.com/kioan000/elm-graphql/releases/download/v1.0.0-alpha.1/kioan000-elm-graphql-1.0.0-alpha.1.tgz elm elm-format
npx elm-graphql https://example.com/graphql --base StarWars --output src
```

The command needs Node 24. It formats the code it writes with elm-format, and
compiles the module of `--scalar-codecs` with elm to check it.
[Install elm-graphql](docs/how-to/install.md) has the details, and
[Your first query](docs/tutorials/your-first-query.md) goes on from there. [CHANGELOG.md](CHANGELOG.md)
lists what changed in each release.

## About this fork

The original is less and less maintained. This fork keeps its public API: the
Elm package, the code the generator writes and the options of the command line
stay the same, so a project can switch to it without changing its code, apart
from the breaking changes in [the changelog](CHANGELOG.md). Git holds the code that
the generator writes for every example, and a test fails when that code
changes. [Switch from dillonkearns/elm-graphql](docs/how-to/switch-from-the-original.md)
lists the steps.

The tooling follows [elm-toolkit](https://github.com/kioan000/elm-toolkit):
Yarn 4 with workspaces, Node 24, TypeScript, and a generator without elm-pages.
The code that comes from the original keeps the notice of its author, in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Development

[CONTRIBUTING.md](CONTRIBUTING.md) explains how to set up the repository, what
each folder holds, the commands, the checks, and how a release is made.

## License

[BSD 3-Clause](LICENSE). The code that comes from the original elm-graphql keeps
its own notice, in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
