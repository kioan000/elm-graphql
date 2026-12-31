# Troubleshooting

Find the message or the symptom, then the cause and what to do.

## The command stops

### `Could not reach <url>`

The command could not open a connection to the server. Check the URL, that the
server is running, and that your machine reaches it.

### `<url> answered the introspection query with status … and these errors`

The server rejected the introspection query.

- If the errors name `isOneOf`, the server does not know `@oneOf`. Pass
  `--one-of-as-records`, which does not ask for it, or update the server.
- If the status is 401 or 403, the server needs a header, such as a token. Add
  it with `--header 'authorization: Bearer …'`.
- If the errors say that introspection is disabled, use a development server,
  or [generate the code from a file](../how-to/generate-from-a-file.md).

### `<url> answered with status …, and not with JSON`

The URL is not the GraphQL endpoint, or a proxy answered in its place. The
message shows the start of the answer. Check the URL, which often ends in
`/graphql`.

### `elm-graphql found some files that it did not generate`

The folder of `--base`, such as `src/Api`, holds Elm files without the header
of the generated code. The command changes nothing. Move your files out of that
folder, or choose another `--base`. See
[What the command writes](command.md#what-the-command-writes).

### `Unable to run elm-format`

elm-format is not on the `PATH`. Add it to the dev dependencies of your
project, `npm install --save-dev elm-format`, and run the command with `npx`.
`--skip-elm-format` writes the code without formatting it.

### `INVALID SCALAR DECODERS FILE`

The module of `--scalar-codecs` does not compile against the generated code. The
compiler error above the dashes says why.
[Decode custom scalars](../how-to/decode-custom-scalars.md#if-something-goes-wrong)
lists what the module needs.

### `Names that clash`

Two fields of `@oneOf` input objects would get the same constructor. The
message names them. Rename one of them in the schema, or pass
`--one-of-as-records`. See [Names](names.md#names-that-clash).

### `Failed to parse schema file as either JSON or SDL`

The file of `--schema-file` is neither the schema language nor the JSON of an
introspection query. The error after the message gives the line.

### `Failed to parse introspection file as JSON`

The file of `--introspection-file` is missing or is not JSON. A file in the
schema language goes with `--schema-file`.

### `Invalid introspection schema`

The JSON is not the result of a complete introspection query. Make it with
[the introspection query of this repository](../introspection-query.gql), or use
`--schema-file` with the schema language.

### An error about the options

- `give one source of the schema`: pass exactly one of a URL,
  `--introspection-file` and `--schema-file`.
- `--exclude-deprecated and --header only go with a URL`: they change the
  request to the server, so a file cannot use them.
- `Could not parse header`: write a header as `<key>: <value>`, with a colon.
- `I expected an Elm module name`: `--base` and `--scalar-codecs` take a module
  name, such as `Api` or `My.Api`.

`elm-graphql --help` lists the options, and
[The elm-graphql command](command.md) describes them.

## Your project does not compile

### `Map.!: given key is not an element in the map`

The Elm compiler fails this way when your project uses the errors of
`Graphql.Http` but `elm/http` is not a direct dependency. Run
`elm install elm/http`. The cause is
[a bug of the compiler](https://github.com/elm/compiler/issues/1864).

### The generated code does not compile

Two names of the schema became the same name in Elm, such as the types `B` and
`B_`. Rename one of them in the schema. See
[Names that clash](names.md#names-that-clash). For any other error in
the generated code, [report a problem](../how-to/report-a-problem.md).

### Your code stopped compiling after you regenerated

The schema changed. Each error is a place where your code uses the schema as it
was. See [Regenerate after the schema changes](../how-to/regenerate.md).

### elm-review or the editor reports problems in the generated code

The generated code is not written for your rules. Leave its folder out of
elm-review with
[`Review.Rule.ignoreErrorsForDirectories`](https://package.elm-lang.org/packages/jfmengels/elm-review/latest/Review-Rule#ignoreErrorsForDirectories).

## A request fails

### `Invalid <Enum> type, … try re-running the @kioan000/elm-graphql CLI`

The server sent an enum value that the generated code does not know, because
the schema got the value after you generated the code.
[Regenerate the code](../how-to/regenerate.md).

### The response fails to decode on a null

A selection used `SelectionSet.nonNullOrFail` or `nonNullElementsOrFail`, and
the server sent null. Remove the call and handle the `Maybe`, or make the field
non-null in the schema.

### The server says that an argument is missing, but the code compiled

The schema marks the argument as optional, because its type is nullable, but
the server wants it, or wants one of several. The schema cannot say so. Pass
the argument as `Present`.

### Every request fails with `NetworkError` in the browser

The server does not allow requests from the origin of your page. Configure
CORS on the server.

[Back to the documentation](../README.md)
