# End-to-end tests

Code that the command generates from schemas with difficult names and edge
cases, and Elm programs that use it. `yarn test`, at the root of the repository,
runs [`scripts/check-generated.ts`](../../scripts/check-generated.ts). That
script generates this code again, fails when it differs from Git, and compiles
every module here. When the code compiles, the generator handled the case.

## The schemas and their code

| Schema                                                             | Generated code                     | What it covers                                                                                                                                    |
| ------------------------------------------------------------------ | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`end-to-end-schema.json`](end-to-end-schema.json)                 | `src/Normalize`                    | Names that are not valid in Elm, such as reserved words (`type`) and names that start with `_` (`_droid`, `_Episode`), and the names they become. |
| [`edge-cases.gql`](edge-cases.gql)                                 | `src/EdgeCases`                    | A schema in the GraphQL schema language: interfaces that implement other interfaces, and nested lists in an input object.                         |
| [`../examples/github-schema.json`](../examples/github-schema.json) | `no-format-example/GithubNoFormat` | The GitHub API, generated with `--skip-elm-format`: the code as the generator writes it, before elm-format.                                       |

Do not edit the generated code. When a change to the generator changes it on
purpose, generate it again with `yarn test` and commit it with the change.

## The API snapshots

[`api/`](api) holds one file for each set of generated code: the API that the
set exposes, one line for each value or type, as
[`workspaces/elm-api`](../elm-api) reads it. `check-generated` fails when the
API of the generated code differs from its snapshot, and shows the lines that
changed. The snapshots do not depend on the formatting, the imports or the
order of the code: the GitHub code with and without elm-format gives the same
lines. After a deliberate change to the API, run `yarn api:update` from the root
and commit the snapshots with the change.

## The programs

- [`src/NormalizeDemo.elm`](src/NormalizeDemo.elm) builds a query with the
  modules of `src/Normalize` and shows the document that it sends.
- [`src/ConflictingSelections.elm`](src/ConflictingSelections.elm) selects
  the field `id` on every member of a union, where it has a different type on
  each one. The library gives the fields different aliases, so the query is
  valid.

The [`elm.json`](elm.json) of this folder takes the library from
[`../elm-library/src`](../elm-library/src) and the helpers of the examples from
[`../examples/src`](../examples/src).
