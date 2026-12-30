# Generate the code from a file

Generate the Elm code from a schema saved in a file. Use a file when the server
does not answer the introspection query, when it is not running, or to keep
the schema in your repository.

## Before you start

- [elm-graphql is installed](install.md) in your project.
- You have the schema in one of two forms:
  - the schema language of GraphQL, as in `type Query { … }`, often in a file
    called `schema.graphql`;
  - the JSON result of an introspection query, often called `schema.json`.

## Steps

1. Run the command with the option of your file:

   - for a file in the schema language:

     ```sh
     npx elm-graphql --schema-file schema.graphql --base Api --output src
     ```

   - for the result of an introspection query:

     ```sh
     npx elm-graphql --introspection-file schema.json --base Api --output src
     ```

2. Save the command as a script of your `package.json`, as in
   [Generate the code from a server](generate-from-a-server.md).

## Result

The command prints `Success!`, and the generated modules are in `src/Api`.

## If you make the introspection file yourself

Send [the introspection query of this repository](../introspection-query.gql)
to the server, and save the JSON that it answers. The file can hold the whole
answer, with `data.__schema`, or only `__schema`.

The query asks for `isOneOf`, so that the command knows which input objects have
`@oneOf`. A server that does not know `@oneOf` rejects it. For such a server,
remove `isOneOf` from the query: the input objects are then records, as with
`--one-of-as-records`. An introspection file made by another tool, without
`isOneOf`, gives records too.

## If something goes wrong

- `Failed to parse introspection file as JSON`: the file of
  `--introspection-file` is not JSON. A file in the schema language goes with
  `--schema-file`.
- The command says that it found files it did not generate: the folder
  `src/Api` holds a file of yours. Move it, or choose another `--base`.

[Troubleshooting](../reference/troubleshooting.md) lists the other messages.

[Back to the documentation](../README.md)
