# The elm-graphql command

The command reads the schema of a GraphQL API and writes Elm modules for it.
The generated code uses [the Elm library](../elm-library/README.md) of this
repository, `dillonkearns/elm-graphql`, to build type-safe queries and
mutations, and to decode their responses.

This workspace is the npm package `@kioan000/elm-graphql`. It is not on the npm
registry: you install the archive attached to a release.

## Install

Each [release](https://github.com/kioan000/elm-graphql/releases) of this
repository has the archive of the command, named after the package and its
version. Install it by URL as a dev dependency, with elm and elm-format:

```sh
npm install --save-dev https://github.com/kioan000/elm-graphql/releases/download/v1.0.0-alpha.1/kioan000-elm-graphql-1.0.0-alpha.1.tgz elm elm-format
```

npm writes the URL in your `package.json`, so everyone on the project installs
the same archive. The archive holds the command already built, which runs on
Node 24. The command formats the code it writes with elm-format, and fails
without it unless you pass `--skip-elm-format`. With `--scalar-codecs` it also
runs `elm make` to check your codecs. As dev dependencies of the project, elm
and elm-format are on the `PATH` of `npx`.

The generated code needs the Elm package `dillonkearns/elm-graphql`, version
5.0.12 from package.elm-lang.org, and `elm/json`:

```sh
elm install dillonkearns/elm-graphql
elm install elm/json
```

Then generate the code:

```sh
npx elm-graphql https://example.com/graphql --base StarWars --output src
```

To try a change that is not in a release yet, make the archive in a clone of
the repository, then install `workspaces/cli/elm-graphql.tgz` instead of the
URL:

```sh
yarn workspace @kioan000/elm-graphql pack --out elm-graphql.tgz
```

Every generated file starts with a header that says not to edit it. Before it
writes, the command looks at the Elm files in the folder of `--base`. If one of
them has no such header, it stops and changes nothing. Otherwise it deletes them
all and writes the new ones. The files that the original
`@dillonkearns/elm-graphql` generated have the same header, so the command
replaces them too.

## Use it from the repository

```sh
corepack enable
yarn install
yarn build
node workspaces/cli/dist/cli.js https://example.com/graphql --base StarWars --output src
```

The schema can come from three places:

- a URL: the command sends the introspection query to the server. `--header`
  adds an HTTP header, for example an `authorization` token.
- `--schema-file schema.graphql`: a schema in the GraphQL schema language, or
  the JSON result of an introspection query.
- `--introspection-file schema.json`: the JSON result of
  [the introspection query](../../docs/introspection-query.gql). The query asks
  for `isOneOf`, which a server that does not know `@oneOf` rejects. For such a
  server, remove the field `isOneOf` from the query: the input objects are then
  records, as with `--one-of-as-records`.

`--help` lists every option. The command formats the generated code with
elm-format, which must be on the `PATH`. `--skip-elm-format` turns that off.

## How it works

The command has two parts:

- [`node/`](node): the TypeScript of the command, in two layers.
  [`result-api.ts`](node/result-api.ts) does the work: it reads the schema,
  starts the generator with it, and writes, formats and checks the files that
  the generator sends back. Every step returns a `Result`, and a failure is a
  `GenerateError` ([`generate-error.ts`](node/generate-error.ts)), which says
  what went wrong and turns into a message in the style of elm-toolkit. The
  package exports this layer as `@kioan000/elm-graphql/result-api`.
  [`program.ts`](node/program.ts) is the command on top of it: it reads the
  options with commander, calls `generate`, and prints the result. It is the
  only module that prints and sets the exit code. The success goes to stdout
  with cli-lib; the error that stops the command goes to stderr, with the same
  colors, through [`fatal-error.ts`](node/fatal-error.ts).
- [`src/`](src): the code generator, an Elm program. [`Main.elm`](src/Main.elm)
  receives the introspection result through its flags and sends back the
  generated files, or an error, through ports.

The generator writes the code with
[elm-codegen](https://package.elm-lang.org/packages/mdgriffith/elm-codegen/latest/):
it builds the code as Elm values instead of text.
[`GeneratedImports`](src/Graphql/Generator/GeneratedImports.elm) writes each
file, with the imports that the generated code always had: aliases, and the
names they expose, such as `SelectionSet` and `OptionalArgument(..)`.

[`codegen/Gen/`](codegen/Gen) holds what elm-codegen writes for the functions
that the generated code calls: those of `elm/json`, and those of our Elm
package, [`../elm-library`](../elm-library), written from the documentation of
its current API (`elm make --docs`). It is committed: `yarn codegen:install`
([`codegen/install.ts`](codegen/install.ts)) writes it again. Run it whenever
the API of the Elm package changes: `check-generated` compares the documentation
of the package with the one that the helpers were written from, kept as a
SHA-256 in [`codegen/elm-library.sha256`](codegen/elm-library.sha256), and
fails until then. elm-codegen's command line tool runs through `yarn dlx` and
is not a dependency, since it depends on old, deprecated packages.

[`build.ts`](build.ts) builds the command into `dist/`. It writes
`node/versions.ts`, compiles the generator with `--optimize` into
`dist/elm.cjs`, and compiles the TypeScript with
[`tsconfig.build.json`](tsconfig.build.json). `dist/cli.js` is the command.

## Tests

- [`tests/`](tests): the Elm tests of the generator, run by `elm-test`.
- [`cli-tests/`](cli-tests): tests that run the built command from the
  outside. They check which options it accepts, the files it writes, and that it
  fails with exit code 1 on wrong arguments, naming the problem.
- [`scripts/messages.ts`](scripts/messages.ts), run by `yarn messages`, prints
  every message that a user can see: each case of `GenerateError`, from a real
  call, and the output of the command for a success, the help, the versions and
  the wrong arguments. Read it after you change a message.
- [`scripts/check-generated.ts`](../../scripts/check-generated.ts), at the root
  of the repository, generates the code of the examples and of the end-to-end
  tests again. It fails when that code differs from Git.

| Command             | What it does                                   |
| ------------------- | ---------------------------------------------- |
| `yarn build`        | Builds the command into `dist/`                |
| `yarn test`         | Runs the Elm tests, builds, runs `cli-tests/`  |
| `yarn test:cli`     | Builds the command and runs `cli-tests/`       |
| `yarn messages`     | Builds the command and prints all its messages |
| `yarn typecheck`    | Checks the TypeScript                          |
| `yarn elm-review`   | Runs elm-review with [`review/`](../../review) |
| `yarn format:check` | Checks that the Elm code is formatted          |

Run them in this folder, or from the root with
`yarn workspace @kioan000/elm-graphql run <command>`.

## Reproduce a problem

[`reproducing-issues/`](reproducing-issues) holds a small schema. Change it until
it shows the problem, then run `yarn reproduce-error` from the root: the
generated code goes to `reproducing-issues/gen`. See
[its README](reproducing-issues/README.md).
