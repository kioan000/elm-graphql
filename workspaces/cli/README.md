# The elm-graphql command

The command reads the schema of a GraphQL API and writes Elm modules for it.
The generated code uses [the Elm library](../elm-library/README.md) of this
repository, `dillonkearns/elm-graphql`, to build type-safe queries and
mutations, and to decode their responses.

This workspace is the npm package `@dillonkearns/elm-graphql`. The fork does not
publish it, so build it from the repository.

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
  [the introspection query](../../docs/introspection-query.gql).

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

The generator is moving to
[elm-codegen](https://package.elm-lang.org/packages/mdgriffith/elm-codegen/latest/),
one kind of module at a time: it builds the code as Elm values instead of text.
Done: enums, the modules of scopes (`Object`, `Union`, `Interface`),
`VerifyScalarCodecs`, `ScalarCodecs`, `Scalar`, `InputObject`, unions,
objects, with their fields (`Graphql.Generator.Field`), and `Query`, `Mutation`
and `Subscription`, which are objects too. Interfaces still write text, with the
fields of `Graphql.Generator.FieldText`, which goes away once they move.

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
- [`tests/Migration/`](tests/Migration): tests for the move of the generator
  to elm-codegen. For random input, the old and the new generator must write
  the same program, as `ElmApi.Compare` of [`../elm-api`](../elm-api) sees it.
  The old generators, kept word for word, are in
  [`tests/Migration/Legacy/`](tests/Migration/Legacy); that folder goes away
  when the move is over. The fuzzers of the input are in
  [`tests/GraphqlFuzz.elm`](tests/GraphqlFuzz.elm).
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
`yarn workspace @dillonkearns/elm-graphql run <command>`.

## Reproduce a problem

[`reproducing-issues/`](reproducing-issues) holds a small schema. Change it until
it shows the problem, then run `yarn reproduce-error` from the root: the
generated code goes to `reproducing-issues/gen`. See
[its README](reproducing-issues/README.md).
