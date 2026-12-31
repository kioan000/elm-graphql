# Report a problem with the generated code

When the command fails on your schema, or writes code that does not compile or
does not work, open an issue with a schema that shows the problem. A small
schema lets someone else run the command and see the same thing.

## Before you start

- You have Node 24 and Git.
- You can see the problem with your schema.

## Steps

1. Clone the repository and install its dependencies:

   ```sh
   git clone https://github.com/kioan000/elm-graphql.git
   cd elm-graphql
   corepack enable
   yarn install
   ```

2. Put the part of your schema that causes the problem in
   `workspaces/cli/reproducing-issues/schema.graphql`. The file can also hold
   the JSON result of [the introspection query](../introspection-query.gql).

3. Generate the code from it:

   ```sh
   yarn reproduce-error
   ```

   The command builds the generator from the repository and writes the code in
   `workspaces/cli/reproducing-issues/gen`.

4. Remove from the schema everything that the problem does not need, and run
   step 3 again each time, until the schema is as small as you can make it.

5. [Open an issue](https://github.com/kioan000/elm-graphql/issues/new) with:
   - the schema;
   - what the command printed, or the compiler error, or what the code does;
   - what you expected instead;
   - the output of `npx elm-graphql --version` in your project.

## Result

The issue has a schema and a command that show the problem on any machine.

If your API is public, the URL of the server can replace the schema.

[Back to the documentation](../README.md)
