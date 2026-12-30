# Install elm-graphql

Add to an Elm project the Elm package that the generated code uses, and the
command that generates it.

## Before you start

- You have an Elm project, with an `elm.json`.
- You have Node 24 and npm, and the project has a `package.json`. If it has
  none, run `npm init -y`.

## Steps

1. Add the Elm package and `elm/json`, which the generated code uses:

   ```sh
   elm install dillonkearns/elm-graphql
   elm install elm/json
   ```

2. Add the command, with elm and elm-format, as dev dependencies of the
   project. The command is not on the npm registry: install the archive of a
   [release](https://github.com/kioan000/elm-graphql/releases) by its URL.

   ```sh
   npm install --save-dev https://github.com/kioan000/elm-graphql/releases/download/v1.0.0/kioan000-elm-graphql-1.0.0.tgz elm elm-format
   ```

3. Check that the command runs:

   ```sh
   npx elm-graphql --version
   ```

## Result

The command prints its version and the version of the Elm package that its
code needs:

```text
npm version 1.0.0
Targeting elm package dillonkearns/elm-graphql@5.0.12
```

npm writes the URL of the archive in your `package.json`, so everyone on the
project installs the same version. Next,
[generate the code from a server](generate-from-a-server.md) or
[from a file](generate-from-a-file.md).

## If something goes wrong

- `npm install` fails with a 404: the URL names a version that has no
  release. Take the URL of the archive from the page of a release.
- `npx elm-graphql` says that Node is too old: the command needs Node 24.
- To try a change that is not in a release yet, make the archive in a clone of
  this repository with
  `yarn workspace @kioan000/elm-graphql pack --out elm-graphql.tgz`, and install
  `workspaces/cli/elm-graphql.tgz` instead of the URL.

[Back to the documentation](../README.md)
