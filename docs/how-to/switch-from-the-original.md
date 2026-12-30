# Switch from dillonkearns/elm-graphql

Move a project from the original command, `@dillonkearns/elm-graphql`, to this
fork. The Elm package stays the same, `dillonkearns/elm-graphql` 5.0.12, and so
do the options of the command and the names and types of the generated code.
The steps below cover what changes.

## Before you start

- The project generates its code with `@dillonkearns/elm-graphql`, and the
  generated code is in version control, so that you can see what changes.
- You have Node 24. The original command ran on Node 10.

## Steps

1. Replace the command in your `package.json`. Remove the original, and
   [install the fork](install.md):

   ```sh
   npm uninstall @dillonkearns/elm-graphql
   npm install --save-dev https://github.com/kioan000/elm-graphql/releases/download/v1.0.0/kioan000-elm-graphql-1.0.0.tgz elm elm-format
   ```

   The command is still called `elm-graphql`, so the scripts of your
   `package.json` stay as they are.

2. Generate the code again, with your usual script, such as `npm run api`.
   Expect a large diff: the generated modules list what they expose, start
   with the documentation of their fields, no longer import what they do not
   use, and name the fork in their header. The names and the types they expose
   do not change.

3. If the schema comes from a server that does not know `@oneOf`, the command
   stops with an error about `isOneOf`. Add `--one-of-as-records` to the
   script, or update the server.

4. If the schema has input objects with `@oneOf`, they are now custom types
   instead of records: update the code that builds them (below), or add
   `--one-of-as-records` to keep the records.

5. If you keep your own codecs for `--scalar-codecs`, compile the project. Your
   module was a copy of `ScalarCodecs.elm`, and the new copy no longer imports
   `Json.Decode`: add the imports that your codecs use.

6. Compile the project, and fix what the compiler reports.

## Result

The project compiles with the code of the fork. Without `@oneOf` in the
schema, step 2 is usually the only change.

## Input objects with @oneOf

The original generated an input object with `@oneOf` as a record with an
`OptionalArgument` for each field, built with `build<Name>`. The fork generates
a custom type with one constructor for each field, so the compiler checks that
you set exactly one. Take this schema:

```graphql schema
type Query {
  user(by: UserBy!): User!
}

input UserBy @oneOf {
  id: ID
  email: String
}

type User {
  name: String!
}
```

Before, you set one field of the record:

```elm skip
nameByEmail : SelectionSet String RootQuery
nameByEmail =
    Query.user
        { by = buildUserBy (\fields -> { fields | email = Present "ada@example.com" }) }
        User.name
```

Now you use the constructor of the field, and pass its value:

```elm
import Api.InputObject exposing (UserBy(..))
import Api.Object.User as User
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet exposing (SelectionSet)


nameByEmail : SelectionSet String RootQuery
nameByEmail =
    Query.user { by = UserBy_Email "ada@example.com" } User.name
```

Both send `user(by: {email: "ada@example.com"})`.

Two other cases change with `@oneOf`:

- An ordinary input object that contains itself only through a `@oneOf` input
  object no longer needs a wrapper. It was `type CircleInput = CircleInput
CircleInputRaw`, and it is now a record, `type alias CircleInput`. Remove the
  wrapper where you build or match it.
- An input object whose name is also the constructor of a `@oneOf` field, such
  as `SearchInput_Box` when `SearchInput` has a field `box`, can no longer be
  built with its values in order, as in `SearchInput_Box 2`. Write it as a
  record. If it also contains itself, its wrapper is now `SearchInput_Box_`.
  [Names](../reference/names.md#constructors-of-oneof-input-objects) has the
  details.

## Other differences

- Some names of the schema produced invalid Elm and now compile: a type named
  `_` is `Underscore_`, and a name with a digit after its leading underscores
  starts with `Underscore`, as the field `_1`, which is `underscore1_`.
- A description that contains `{-` or `-}` no longer breaks the generated code.
- An interface that no type implements has only its fields, and no
  `fragments`. Its code did not compile before.
- `--skip-validation` now skips the check of the codecs. The original ignored
  it.
- `--help` and the errors about wrong options have a new wording. A script that
  reads those texts needs checking.

[The changelog](../../CHANGELOG.md) lists every change.

[Back to the documentation](../README.md)
