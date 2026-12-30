# The elm-graphql command

The command reads the schema of a GraphQL API and writes Elm modules for it.
The generated code uses [the Elm library](../elm-library/README.md) of this
repository, `dillonkearns/elm-graphql`, to build type-safe queries and
mutations, and to decode their responses.

This workspace is the npm package `@kioan000/elm-graphql`. It is not on the npm
registry: you install it from an archive made with `yarn pack`.

## Install

Your project needs Node 24 and elm-format. The command formats the code it
writes with elm-format, and fails without it unless you pass
`--skip-elm-format`. With `--scalar-codecs` it also runs `elm make` to check
your codecs, so it needs elm too. Both are npm packages, and `npx` finds them
when they are dev dependencies of the project:

```sh
npm install --save-dev elm elm-format
```

The generated code needs the Elm package `dillonkearns/elm-graphql`, version
5.0.12 from package.elm-lang.org, and `elm/json`:

```sh
elm install dillonkearns/elm-graphql
elm install elm/json
```

The command is not on the npm registry. Make its archive from this repository,
which needs Node 24 and Corepack (Corepack comes with Node 24):

```sh
git clone https://github.com/kioan000/elm-graphql.git
cd elm-graphql
corepack enable
yarn install
yarn workspace @kioan000/elm-graphql pack --out elm-graphql.tgz
```

`yarn pack` builds the command, then writes `workspaces/cli/elm-graphql.tgz`.
The archive holds only the built command, so your project does not need Yarn.
Install it as a dev dependency, so that everyone on the project runs the same
version, then run it with `npx`:

```sh
cd /path/to/your/project
npm install --save-dev /path/to/elm-graphql/workspaces/cli/elm-graphql.tgz
npx elm-graphql https://example.com/graphql --base StarWars --output src
```

npm writes the path of the archive in your `package.json`, so everyone else on
the project needs the archive at the same path. You can keep it in the project,
for example in `vendor/elm-graphql.tgz`, and install it from there.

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

- [`node/`](node): the TypeScript of the command. [`cli.ts`](node/cli.ts) reads
  the options with commander, then fetches or reads the schema. It starts the
  generator with the introspection result, and writes and formats the files
  that the generator sends back.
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
- [`scripts/check-generated.ts`](../../scripts/check-generated.ts), at the root
  of the repository, generates the code of the examples and of the end-to-end
  tests again. It fails when that code differs from Git.

| Command             | What it does                                   |
| ------------------- | ---------------------------------------------- |
| `yarn build`        | Builds the command into `dist/`                |
| `yarn test`         | Runs the Elm tests, builds, runs `cli-tests/`  |
| `yarn test:cli`     | Builds the command and runs `cli-tests/`       |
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
