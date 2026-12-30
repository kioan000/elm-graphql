# Regenerate after the schema changes

When the schema of the server changes, generate the code again, so that it
matches the server and the compiler finds the code of yours that no longer
fits.

## Before you start

- You generated the code before, with a script in your `package.json` such as
  `npm run api`.
- The generated code is in version control, or you can see its changes in
  another way.

## Steps

1. Run the command again, with the same options as the first time:

   ```sh
   npm run api
   ```

2. Compile your project:

   ```sh
   npx elm make src/Main.elm --output /dev/null
   ```

3. Fix each error that the compiler reports. Each one is a place where your
   code uses the schema as it was. A field that changed type, a new required
   argument, a new type in a union and a removed enum value all show up here.

## Result

The project compiles against the new schema. The changes to the generated code
show what changed in the schema.

## How the command replaces the old code

The command deletes every Elm file in the folder of `--base`, such as
`src/Api`, and writes the new ones, so a module for a type that is no longer in
the schema goes away. Before that, it checks that each file has the header of
the generated code. If one does not, the command stops and changes nothing:
keep your own modules outside that folder.

## If something goes wrong

- The diff is large, but the schema hardly changed: you are moving from
  `dillonkearns/elm-graphql`, whose generated code looks different. See
  [Switch from dillonkearns/elm-graphql](switch-from-the-original.md).
- A response fails to decode after a deploy of the server, before you
  regenerated: the server sends a value that the old code does not know, such
  as a new enum value. Regenerate, and deploy your program again.

[Back to the documentation](../README.md)
