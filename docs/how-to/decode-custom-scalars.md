# Decode custom scalars into your own types

By default each custom scalar of the schema is a type that wraps a `String`,
such as `DateTime "2026-12-30T10:00:00Z"`. Write codecs for the scalars, and the
generated code decodes and encodes them as your types, such as `Time.Posix`.

## Before you start

- You [generated the code](generate-from-a-server.md) once without
  `--scalar-codecs`, so `Api.ScalarCodecs` exists.

The examples on this page use this schema, where the server sends `DateTime` as
milliseconds since 1970:

```graphql schema --scalar-codecs=ScalarCodecs
scalar DateTime

type Query {
  now: DateTime!
  user(id: ID!): User
}

type User {
  name: String!
}
```

## Steps

1. Copy the generated `src/Api/ScalarCodecs.elm` outside the folder of the
   generated code, as `src/ScalarCodecs.elm`. Remove the two comment lines at
   the top, and rename the module `ScalarCodecs`. The command deletes the files
   in `src/Api` each time it runs, so your module cannot stay there.

2. Change the type of each scalar that you want to decode, and write its codec:
   a decoder from the JSON that the server sends, and an encoder for the
   arguments. Keep the default codec for the others. `ID` is a scalar too:

   ```elm
   module ScalarCodecs exposing (DateTime, Id, codecs)

   import Api.Scalar exposing (defaultCodecs)
   import Json.Decode as Decode
   import Json.Encode as Encode
   import Time


   type alias DateTime =
       Time.Posix


   type alias Id =
       Api.Scalar.Id


   codecs : Api.Scalar.Codecs DateTime Id
   codecs =
       Api.Scalar.defineCodecs
           { codecDateTime =
               { encoder = Time.posixToMillis >> Encode.int
               , decoder = Decode.int |> Decode.map Time.millisToPosix
               }
           , codecId = defaultCodecs.codecId
           }
   ```

3. Generate the code again, with `--scalar-codecs` and the name of your module:

   ```sh
   npx elm-graphql https://example.com/graphql --base Api --output src --scalar-codecs ScalarCodecs
   ```

   Add the option to the script in your `package.json` too, so that it stays
   on every time you regenerate.

## Result

The command prints `Success!`. The fields of a custom scalar now give your type:

```elm
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet exposing (SelectionSet)
import Time


now : SelectionSet Time.Posix RootQuery
now =
    Query.now
```

## If something goes wrong

The command compiles your module against the generated code, and stops with
`INVALID SCALAR DECODERS FILE` when it does not compile. Check that the module:

- is in a source directory of your `elm.json`;
- exposes a type for every custom scalar of the schema, and for `ID`;
- exposes `codecs`, of type `Api.Scalar.Codecs` with those types in the order
  of the generated module.

After a new custom scalar appears in the schema, copy its type and its codec
from the new `src/Api/ScalarCodecs.elm` into your module. The compiler error
above the dashes names what is missing. `--skip-validation` turns the check
off, and then the error appears when you compile your project.

[Back to the documentation](../README.md)
