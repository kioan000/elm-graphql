# Generate the code from a server

Ask a running GraphQL server for its schema, and generate the Elm code for it.

## Before you start

- [elm-graphql is installed](install.md) in your project.
- The server answers the introspection query. Many servers turn introspection
  off in production: use a development server, or
  [generate the code from a file](generate-from-a-file.md).

## Steps

1. Run the command with the URL of the server. `--base` names the module that
   the generated modules go under, and `--output` the folder that holds it:

   ```sh
   npx elm-graphql https://example.com/graphql --base Api --output src
   ```

2. If the server needs a header, such as a token, add it with `--header`.
   Repeat the option for each header:

   ```sh
   npx elm-graphql https://example.com/graphql --base Api --output src --header 'authorization: Bearer abc123'
   ```

3. Save the command as a script of your `package.json`, so that everyone runs
   it the same way:

   ```json
   {
     "scripts": {
       "api": "elm-graphql https://example.com/graphql --base Api --output src"
     }
   }
   ```

   Then `npm run api` generates the code.

## Result

The command prints `Success!`. The generated modules are in `src/Api`, and
your code imports them, such as `Api.Query` and `Api.Object.User`.
[The schema in Elm](../reference/schema-in-elm.md) says what each module
holds.

To leave out the fields that the schema marks `@deprecated`, add
`--exclude-deprecated`.

## If something goes wrong

- `Could not reach https://example.com/graphql`: check the URL, and that the
  server is running.
- The server answers with an error about `isOneOf`: it does not know `@oneOf`.
  Add `--one-of-as-records`, which does not ask for it.
- The server answers with status 401 or 403: add the header that it needs with
  `--header`.
- The command says that it found files it did not generate: the folder
  `src/Api` holds a file of yours. Move it, or choose another `--base`.

[Troubleshooting](../reference/troubleshooting.md) lists the other messages.

[Back to the documentation](../README.md)
