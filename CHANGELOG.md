# Changelog

This fork starts from [dillonkearns/elm-graphql](https://github.com/dillonkearns/elm-graphql), at version 4.3.2 of the command and 5.0.12 of the library. The versions below are those of the npm package of the command, `@kioan000/elm-graphql`, which starts again from 1.0.0. The Elm package keeps the name and the version of the original, `dillonkearns/elm-graphql` 5.0.12.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). A version with a hyphen, such as `1.0.0-alpha.1`, is a pre-release. `yarn release <version>` turns the Unreleased section into the section of that version.

## [Unreleased]

## [1.0.0-alpha.1] - 2026-12-30

### If you use elm-graphql

You can switch from the original without changing your code, apart from the [breaking changes](#breaking-changes) below. Everything else is as in the original: the library has the same functions and types, the command still takes the same options, and the generated modules expose the same names with the same types.

#### Breaking changes

The changes to input objects only matter if your schema uses `@oneOf`, and the change to the introspection query only if your server does not know `@oneOf`. To avoid all of them, pass `--one-of-as-records`: the command then generates records for the whole schema, as it did before, and does not ask the server for `isOneOf`.

```shell
elm-graphql --schema-file schema.graphql --one-of-as-records
```

##### Input objects with `@oneOf` are no longer records

These input objects were records with an optional value for each field. They are now [custom types](#input-objects-with-oneof-are-custom-types) with one constructor per field ([#47](https://github.com/kioan000/elm-graphql/pull/47)).

Take a query that finds a user by id, by email or by membership of an organization:

```graphql
type Query {
  user(by: UserBy!): User
}

type User {
  name: String!
}

input UserBy @oneOf {
  id: ID
  email: String
  membership: MembershipInput
}

input MembershipInput {
  organization: ID!
  number: Int!
}
```

Before, `UserBy` was a record. You built it with `buildUserBy` and set one of its fields:

```elm
byEmail : SelectionSet (Maybe String) RootQuery
byEmail =
    Query.user
        { by = buildUserBy (\fields -> { fields | email = Present "ada@example.com" }) }
        User.name

byMembership : SelectionSet (Maybe String) RootQuery
byMembership =
    Query.user
        { by =
            buildUserBy
                (\fields ->
                    { fields | membership = Present { organization = Id "acme", number = 42 } }
                )
        }
        User.name
```

Now you use the constructor of the field, `UserBy_Id`, `UserBy_Email` or `UserBy_Membership`, and pass its value:

```elm
byEmail : SelectionSet (Maybe String) RootQuery
byEmail =
    Query.user
        { by = UserBy_Email "ada@example.com" }
        User.name

byMembership : SelectionSet (Maybe String) RootQuery
byMembership =
    Query.user
        { by = UserBy_Membership { organization = Id "acme", number = 42 } }
        User.name
```

Both versions send the same queries:

```graphql
user(by: {email: "ada@example.com"})
user(by: {membership: {organization: "acme", number: 42}})
```

The record also let you set both `id` and `email`, or no field at all, and only the server noticed. With the custom type that code does not compile.

##### Input objects that refer to themselves through `@oneOf` lose their wrapper

This concerns an ordinary input object that refers to itself only through one with `@oneOf`, like `CircleInput` here ([#47](https://github.com/kioan000/elm-graphql/pull/47)):

```graphql
input ShapeInput @oneOf {
  circle: CircleInput
  square: Float
}

input CircleInput {
  radius: Float!
  inside: ShapeInput
}
```

It used to need a wrapper, because an Elm type alias cannot contain itself. The custom type now breaks that loop, so `CircleInput` is a plain record and `CircleInputRaw` is gone:

```elm
-- Before
type CircleInput
    = CircleInput CircleInputRaw

-- After
type alias CircleInput =
    { radius : Float
    , inside : OptionalArgument ShapeInput
    }
```

##### Input objects named after a constructor of `@oneOf` change

When the name of an input object is also the constructor of a `@oneOf` field, such as `SearchInput_Box` when `SearchInput` has a field `box`, two things change ([#47](https://github.com/kioan000/elm-graphql/pull/47)):

- You can no longer build it with its values in order, as in `SearchInput_Box 2`. Write it as a record.
- If it also refers to itself, the constructor around its record gets an underscore at the end. A pattern match on `SearchInput_Tree raw` becomes `SearchInput_Tree_ raw`.

See [Names](#names) for examples.

##### A server that does not know `@oneOf` stops the command

With a URL, the command now asks the server for `isOneOf`. A server that does not know `@oneOf` rejects the query, even if the schema has no `@oneOf`, and the command stops. Its error suggests passing `--one-of-as-records`, which never asks for `isOneOf`, or updating the server ([#47](https://github.com/kioan000/elm-graphql/pull/47)).

##### The command needs Node 24

The minimum version was Node 10.12.0 in the original ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

#### Added

##### Input objects with `@oneOf` are custom types

An input object with [`@oneOf`](https://spec.graphql.org/draft/#sec-OneOf-Input-Objects) takes exactly one of its fields. The command now generates it as a custom type with one constructor per field, so the Elm compiler rejects a value with no field or with two ([#47](https://github.com/kioan000/elm-graphql/pull/47)).

```graphql
input ShapeFilter @oneOf {
  id: ID
  name: String
  createdAt: DateTime
}
```

```elm
type ShapeFilter
    = ShapeFilter_Id Api.ScalarCodecs.Id
    | ShapeFilter_Name String
    | ShapeFilter_CreatedAt Api.ScalarCodecs.DateTime
```

Constructors are always named after the input object and the field, with an underscore between them. Pass the value of the field:

```elm
import Api.InputObject exposing (ShapeFilter(..), ShapeInput(..))

Api.Query.shapes (\optionals -> { optionals | filter = Present (ShapeFilter_Name "circle") })
-- shapes(filter: {name: "circle"})

Api.Mutation.createShape { shape = ShapeInput_Square 2.5 }
-- createShape(shape: {square: 2.5})
```

`case` works on these values too:

```elm
describe : ShapeFilter -> String
describe filter =
    case filter of
        ShapeFilter_Id (Id id) ->
            "the shape " ++ id

        ShapeFilter_Name name ->
            "the shapes named " ++ name

        ShapeFilter_CreatedAt _ ->
            "the shapes of a moment"
```

###### Null values and recursion

GraphQL does not accept null for the field you set, so a constructor takes a plain value and not a `Maybe`. Items inside a list can still be null, as in `labels: [String]`:

```elm
ShapeInput_Labels [ Just "a", Nothing ]
-- {labels: ["a", null]}
```

A field can contain its own input object, directly, in a list or through another input object:

```elm
ShapeInput_Group [ ShapeInput_Square 0.5, ShapeInput_Type "dot" ]
-- {group: [{square: 0.5}, {type: "dot"}]}

ShapeInput_Circle { radius = 1.5, center = Absent, inside = Present (ShapeInput_Kind Triangle) }
-- {circle: {radius: 1.5, inside: {kind: TRIANGLE}}}
```

###### Names

Types keep the names they have in the schema, and queries always use the original field names. Some constructors are less obvious:

| Field of `SearchInput` | Constructor                                    | Note                                                              |
| ---------------------- | ---------------------------------------------- | ----------------------------------------------------------------- |
| `type`                 | `SearchInput_Type`                             | `type` is reserved in Elm, but not as part of a longer name.      |
| `_and`                 | `SearchInput_And_`                             | A leading underscore moves to the end, as in all generated names. |
| `userId` and `user_id` | `SearchInput_UserId` and `SearchInput_User_id` | Two fields, two constructors.                                     |
| `byId`                 | `SearchInput_ById`                             | The field `id` of `SearchInputBy` gives `SearchInputBy_Id`.       |
| `circle`               | `SearchInput_Circle`                           | An input object can still be called `SearchInputCircle`.          |

`SearchInput_Circle` is a constructor and `SearchInputCircle` is a type, which is easy to misread. It helps to expose only the constructors and to write types with their module:

```elm
import Api.InputObject as InputObject exposing (SearchInput(..))

circle : InputObject.SearchInputCircle
circle =
    { radius = 1.5 }

input : InputObject.SearchInput
input =
    SearchInput_Circle circle
```

A schema can also have an input object called `SearchInput_Box` while `SearchInput` has a field `box`. `SearchInput_Box` is then both a type and the constructor of the field. Write the input object as a record:

```elm
SearchInput_Box { side = 2 }
```

You cannot build this one input object with its values in order, as in `SearchInput_Box 2`, because that name now belongs to the field. Other records still allow it.

If the input object also refers to itself, use its `build` function:

```elm
SearchInput_Tree (InputObject.buildSearchInput_Tree { name = "a" } identity)
```

The wrapper of its record is called `SearchInput_Tree_`, with an underscore at the end. This happens only when the name is taken.

Two fields can end up with the same constructor if the schema has names such as `By_Id` in `Search` and `id` in `Search_By`. The command then stops and tells you which fields clash:

```text
Some @oneOf fields would get the same constructor, and the generated code would not compile:

- Search_By_Id: By_Id of Search, and id of Search_By

Rename one of the fields in the schema, or use --one-of-as-records to generate records instead.
```

###### Where the schema comes from

The command can only generate custom types if it knows which input objects have `@oneOf`:

| Source                               | What happens                                                                                                                                   |
| ------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| A schema file (`--schema-file`)      | The file says which ones do.                                                                                                                   |
| An introspection file                | The file says it only if the introspection query asked for `isOneOf`. Otherwise you get records.                                               |
| A URL                                | The command asks the server for `isOneOf`.                                                                                                     |
| A server that does not know `@oneOf` | The server rejects the query and the command stops. It suggests `--one-of-as-records`, which never asks for `isOneOf`, or updating the server. |

See also the [FAQ](docs/FAQ.md#how-do-i-use-input-objects-with-oneof).

#### Changed

##### The npm package is called `@kioan000/elm-graphql`

The command is still `elm-graphql` and takes the same options. The package is not on the npm registry: in your `package.json`, replace `@dillonkearns/elm-graphql` with the archive that [the README of the command](workspaces/cli/README.md#install) explains how to make. The Elm package keeps its name, `dillonkearns/elm-graphql`, and the generated code compiles with version 5.0.12 from package.elm-lang.org.

The header of every generated file now names `kioan000/elm-graphql` and links to this repository. The command still recognizes the files that the original generated, and replaces them. The decoders of enums now tell you to run `@kioan000/elm-graphql` again when they get a value they do not know.

##### Generated modules look different but expose the same API

Expect a large diff the first time you regenerate, even though names and types stay the same ([#29](https://github.com/kioan000/elm-graphql/pull/29)).

Each module now lists what it exposes, and starts with documentation of its fields and their argument types ([#42](https://github.com/kioan000/elm-graphql/pull/42)):

```elm
-- Before
module Swapi.ScalarCodecs exposing (..)

-- After
module Swapi.ScalarCodecs exposing (Id, PosixTime, codecs)
```

Some expressions look different but do the same thing:

```elm
-- Before
(Basics.identity >> Decode.nullable)

-- After
(\decoder -> decoder |> Decode.nullable)
```

The generated modules no longer import what they do not use. If you copy `ScalarCodecs.elm` to write your own codecs, you now have to add `import Json.Decode as Decode` yourself.

##### The command words its messages differently

`--help` now describes each option, and the errors about wrong options have a new wording ([#12](https://github.com/kioan000/elm-graphql/pull/12)). If a script of yours reads those texts, check it.

##### The command installs 2 packages instead of 21

It now depends only on `commander` and `graphql`, both at their latest major version ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#12](https://github.com/kioan000/elm-graphql/pull/12), [#18](https://github.com/kioan000/elm-graphql/pull/18)). On 27 December 2026 `npm audit` reported no vulnerabilities in them, and three moderate ones in the packages that the original installs.

The Elm library has the same dependencies as before, so your `elm.json` does not change.

#### Fixed

##### The command

- `--skip-validation` had no effect: the command checked the `--scalar-codecs` module anyway. It now skips the check ([#12](https://github.com/kioan000/elm-graphql/pull/12)).
- `--help` crashed with exit code 13 and called the command `elm-pages run Main` ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- When the server did not answer, the command printed elm-pages internals. It now says which URL it could not reach, or what the server answered ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- On Windows, the command failed at the elm-format step, because the backslash at the end of the output folder broke the path ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

##### Schemas whose generated code did not compile

A type named `_`, and names with a digit after the first underscores, became invalid Elm names ([#24](https://github.com/kioan000/elm-graphql/pull/24)). All the other names stay as they were.

| GraphQL name | Before        | Now              |
| ------------ | ------------- | ---------------- |
| type `_`     | `underscore_` | `Underscore_`    |
| type `__2d`  | `2d__`        | `Underscore2d__` |
| field `_1`   | `1_`          | `underscore1_`   |

A description with `{-` or `-}` in it opened or closed an Elm comment ([#27](https://github.com/kioan000/elm-graphql/pull/27)). The generator now writes the brace as an HTML entity, which the documentation still shows as a brace.

An interface that no type implements had a `Fragments` type without a type variable, but `fragments` used it with one. The module of such an interface now contains only its fields ([#56](https://github.com/kioan000/elm-graphql/pull/56)).

#### Known problems

As in the original, the code does not compile when two names of the schema become the same name in Elm. Examples are the types `B` and `B_`, or the fields `_a` and `a_` of one type.

### If you read or maintain the source

#### Why the fork is built this way

##### Without elm-pages

The generator was an elm-pages script, although all it does is read a schema and write files. For that it carried 37 indirect Elm packages and a 1.5 MB bundle. It was also stuck on elm-pages 3.0.23, because later versions need the Lamdera compiler. A plain Elm program that talks to Node through ports does the same job, and the `--help` crash went away with elm-pages ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

##### Yarn 4 workspaces

A single `package.json` mixed the library, the command and the end-to-end tests, while the examples had three npm projects of their own. Now each part declares only what it uses, and there is one lockfile instead of four. The versions of the shared tools are written once, in the catalog of `.yarnrc.yml`. The layout is the one of [elm-toolkit](https://github.com/kioan000/elm-toolkit), so both repositories work the same way ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#22](https://github.com/kioan000/elm-graphql/pull/22)).

##### Node 24

Node 24 is a long-term support release, and elm-toolkit, whose packages build the command and the examples, requires it. It runs TypeScript directly, so the scripts of the repository need no build step. The command itself now uses what Node already has, such as `fetch`, instead of `graphql-request`, `glob` and `cross-spawn` ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#18](https://github.com/kioan000/elm-graphql/pull/18)).

#### Generator and command

The code generator has been completely rewritten and now uses [elm-codegen](https://package.elm-lang.org/packages/mdgriffith/elm-codegen/latest/). Every module it writes is built from Elm values, while the original put together pieces of text ([#29](https://github.com/kioan000/elm-graphql/pull/29)).

- The calls to `elm/json` and to our Elm library go through the helpers in `workspaces/cli/codegen/Gen`. Run `yarn codegen:install` in `workspaces/cli` when the API of the library changes ([#33](https://github.com/kioan000/elm-graphql/pull/33)).
- `workspaces/cli/node` reads the options with `commander`, gets the schema and writes the files. The Elm program in `workspaces/cli/src` only turns the schema into code ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#12](https://github.com/kioan000/elm-graphql/pull/12)).
- For `@oneOf`, `OneOfConstructor` names the constructors and `OneOfClashes` finds two fields that would share one ([#47](https://github.com/kioan000/elm-graphql/pull/47)).

#### Dependencies and security

The npm and Elm dependencies have been brought up to date, except those of the Elm library, whose `elm.json` is the same as in the original.

| Dependency   | Original | Fork   | Changed in                                               |
| ------------ | -------- | ------ | -------------------------------------------------------- |
| Elm compiler | 0.19.1   | 0.19.3 | ([#11](https://github.com/kioan000/elm-graphql/pull/11)) |
| elm-format   | 0.8.3    | 0.8.8  | ([#11](https://github.com/kioan000/elm-graphql/pull/11)) |
| TypeScript   | 5.8      | 7.1    | ([#52](https://github.com/kioan000/elm-graphql/pull/52)) |
| `graphql`    | 16       | 17     | ([#18](https://github.com/kioan000/elm-graphql/pull/18)) |

Dependabot has closed 488 security alerts, 29 of them critical. The original had 444 of these in its four `package-lock.json` files, which are gone ([#11](https://github.com/kioan000/elm-graphql/pull/11)). Another 28 were in `tar`, now forced to version 8.2.1 ([#15](https://github.com/kioan000/elm-graphql/pull/15), [#58](https://github.com/kioan000/elm-graphql/pull/58)). The last 16 came through `html-webpack-plugin`, which only the examples use: 8 in `domutils` and `css-what`, first fixed by forcing newer versions ([#55](https://github.com/kioan000/elm-graphql/pull/55)), and 8 in `html-minifier-terser`, which no release fixes. The examples now write their page with a small webpack plugin, and `html-webpack-plugin` is gone ([#58](https://github.com/kioan000/elm-graphql/pull/58)).

CodeQL also reported two problems in an old compiled page, which nothing used and is now deleted ([#16](https://github.com/kioan000/elm-graphql/pull/16)).

Dependabot now checks npm, Elm and the GitHub Actions every week, and opens a single pull request for the small updates of each ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#17](https://github.com/kioan000/elm-graphql/pull/17)).

#### Cleanup

- Files that nothing used are gone, such as the elm-analyse configuration, an introspection result that had not been read since 2018 and the guides for moving from Elm 0.18 to 0.19 ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- So are the old entry point of the command and the tools `elm-live`, `elm-hot`, `elm-hot-loader` and `elm-tooling`. The Elm tools now come from npm ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- The library and the generator had two copies of the elm-review configuration and now share one ([#22](https://github.com/kioan000/elm-graphql/pull/22)).

#### Repository and tooling

- The library, the command, the examples and the end-to-end tests each have a folder in `workspaces/` ([#22](https://github.com/kioan000/elm-graphql/pull/22)).
- The scripts are in TypeScript, and Prettier formats the files that are not Elm ([#11](https://github.com/kioan000/elm-graphql/pull/11), [#13](https://github.com/kioan000/elm-graphql/pull/13)).
- elm-review now applies six default rules that the original had commented out: `NoUnused.Variables`, `NoUnused.Parameters`, `NoUnused.Patterns`, `NoUnused.CustomTypeConstructors`, `NoImportingEverything` and `NoInconsistentAliases` ([#11](https://github.com/kioan000/elm-graphql/pull/11)). It also limits the cognitive complexity of each function to 12 ([#25](https://github.com/kioan000/elm-graphql/pull/25)).
- Everything for publishing the Elm and npm packages is gone: the CI steps, the npm settings and the release notes. CI does not publish to GitHub Pages either ([#11](https://github.com/kioan000/elm-graphql/pull/11)).

#### Tests and examples

- `scripts/check-generated.ts` regenerates and compiles the code of the examples and the end-to-end tests, and fails if it differs from Git ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- `elm-graphql.onrender.com` no longer answers, so the examples use a Star Wars server that runs in the browser ([#11](https://github.com/kioan000/elm-graphql/pull/11)).
- The end-to-end schemas are now in `workspaces/end-to-end/schemas`, each named after the modules it generates ([#47](https://github.com/kioan000/elm-graphql/pull/47)).

[Unreleased]: https://github.com/kioan000/elm-graphql/compare/v1.0.0-alpha.1...HEAD
[1.0.0-alpha.1]: https://github.com/kioan000/elm-graphql/releases/tag/v1.0.0-alpha.1
