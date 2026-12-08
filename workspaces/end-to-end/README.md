# End-to-end tests

Code that the command generates from schemas with difficult names and edge
cases, and Elm programs that use it. `yarn test`, at the root of the repository,
runs [`scripts/check-generated.ts`](../../scripts/check-generated.ts). That
script generates this code again, fails when it differs from Git, and compiles
every module here. When the code compiles, the generator handled the case.

## The schemas and their code

| Schema                                                             | Generated code                     | What it covers                                                                                                                                                  |
| ------------------------------------------------------------------ | ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`end-to-end-schema.json`](end-to-end-schema.json)                 | `src/Normalize`                    | Names that are not valid in Elm, such as reserved words (`type`) and names that start with `_` (`_droid`, `_Episode`), and the names they become.               |
| [`edge-cases.gql`](edge-cases.gql)                                 | `src/EdgeCases`                    | A schema in the GraphQL schema language: interfaces that implement other interfaces, an interface that no type implements, and nested lists in an input object. |
| [`one-of.gql`](one-of.gql)                                         | `src/OneOf`                        | Input objects of `@oneOf`: custom types, one of them recursive, and an input object whose loop goes through one.                                                |
| [`one-of.gql`](one-of.gql)                                         | `src/OneOfAsRecords`               | The same schema with `--one-of-as-records`: the input objects of `@oneOf` are records, as in the versions before.                                               |
| [`../examples/github-schema.json`](../examples/github-schema.json) | `no-format-example/GithubNoFormat` | The GitHub API, generated with `--skip-elm-format`: the code as the generator writes it, before elm-format.                                                     |

Do not edit the generated code. When a change to the generator changes it on
purpose, generate it again with `yarn test` and commit it with the change.

## The programs

- [`src/NormalizeDemo.elm`](src/NormalizeDemo.elm) builds a query with the
  modules of `src/Normalize` and shows the document that it sends.
- [`src/ConflictingSelections.elm`](src/ConflictingSelections.elm) selects
  the field `id` on every member of a union, where it has a different type on
  each one. The library gives the fields different aliases, so the query is
  valid.

## The tests

[`tests/OneOfTests.elm`](tests/OneOfTests.elm) builds mutations with the input
objects of `src/OneOf` and checks the arguments of the document that they send.
`yarn test` runs them, with the tests of the other workspaces.

The [`elm.json`](elm.json) of this folder takes the library from
[`../elm-library/src`](../elm-library/src) and the helpers of the examples from
[`../examples/src`](../examples/src).
