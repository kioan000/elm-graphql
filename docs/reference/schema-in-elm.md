# The schema in Elm

Every part of a GraphQL schema has a section here, in the order of
[the GraphQL specification](https://spec.graphql.org/October2021/), with the Elm
code that the command generates for it. Each section has a small schema, and
code that uses what the command generates from it, with the default base module
`Api`.

## Generated modules

| Module                   | What it holds                                                                                                                                 |
| ------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `Api.Query`              | One function for each field of the query type.                                                                                                |
| `Api.Mutation`           | One function for each field of the mutation type, if the schema has one.                                                                      |
| `Api.Subscription`       | One function for each field of the subscription type, if the schema has one.                                                                  |
| `Api.Object`             | One type for each object type, used as the scope of its selection sets.                                                                       |
| `Api.Object.<Name>`      | One function for each field of the object type `<Name>`.                                                                                      |
| `Api.Interface`          | One type for each interface.                                                                                                                  |
| `Api.Interface.<Name>`   | The fields of the interface `<Name>`, and `fragments` to select the fields of each type that implements it.                                   |
| `Api.Union`              | One type for each union.                                                                                                                      |
| `Api.Union.<Name>`       | `fragments`, to select the fields of each member of the union `<Name>`.                                                                       |
| `Api.Enum.<Name>`        | The custom type of the enum `<Name>`, with `list`, `decoder`, `toString` and `fromString`.                                                    |
| `Api.InputObject`        | The type of each input object, with the functions that build and encode it.                                                                   |
| `Api.Scalar`             | One type for each custom scalar and for `ID`, and the functions that define their codecs.                                                     |
| `Api.ScalarCodecs`       | The default codecs of the custom scalars. It is also a starting point for your own, see [custom scalars](../how-to/decode-custom-scalars.md). |
| `Api.VerifyScalarCodecs` | A check that the module of `--scalar-codecs` has the right types. The command compiles it when you pass that option.                          |

The module names come from the names of the schema, as
[Names](names.md) explains.

## Operations

A query, a mutation and a subscription each start at the root type of their
operation. Each field of a root type is a function in `Api.Query`,
`Api.Mutation` or `Api.Subscription`, and its scope is `RootQuery`,
`RootMutation` or `RootSubscription`. Only a selection set of that scope can be
sent as that operation.

```graphql schema
type Query {
  greeting: String!
}

type Mutation {
  count: Int!
}

type Subscription {
  ticks: Int!
}
```

```elm
import Api.Mutation as Mutation
import Api.Query as Query
import Api.Subscription as Subscription
import Graphql.Operation exposing (RootMutation, RootQuery, RootSubscription)
import Graphql.SelectionSet exposing (SelectionSet)


greeting : SelectionSet String RootQuery
greeting =
    Query.greeting


count : SelectionSet Int RootMutation
count =
    Mutation.count


ticks : SelectionSet Int RootSubscription
ticks =
    Subscription.ticks
```

[Send a query or a mutation](../how-to/send-a-request.md) shows how to send
them, and [Use subscriptions](../how-to/use-subscriptions.md) how to receive a
subscription.

## Objects and fields

Each object type has a module with one function for each field. A field with a
scalar or an enum type is a `SelectionSet` of its value. A field with an object
type takes the selection set of that object, and gives what that selection
decodes to.

`SelectionSet.map2` and the other `map` functions combine fields into your own
types. The order of the arguments is the order of the fields in your type.

```graphql schema
type Query {
  me: User!
}

type User {
  name: String!
  team: Team!
}

type Team {
  name: String!
}
```

```elm
import Api.Object
import Api.Object.Team as Team
import Api.Object.User as User
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


type alias Me =
    { name : String
    , team : String
    }


me : SelectionSet Me RootQuery
me =
    Query.me user


user : SelectionSet Me Api.Object.User
user =
    SelectionSet.map2 Me
        User.name
        (User.team Team.name)
```

`me` asks for `name` twice, once for the user and once for its team. They are
in different selections, so the query needs no alias. When one selection asks
for the same field more than once, the library adds the aliases, as
[Selection sets](../explanation/selection-sets.md#aliases-are-added-for-you)
explains.

## Arguments

A field with arguments takes them before its selection set:

- the required arguments as a record;
- the optional arguments as a function that changes the record of their
  default values, which are all `Absent`.

An argument is optional in Elm when its type is nullable. A field with both
kinds takes the function of the optional ones first.

GraphQL also makes an argument optional when it has a default value, as
`limit: Int! = 10`. The generated code does not: such an argument is required,
and you pass its value. The same goes for an input field with a default value.

```graphql schema
type Query {
  user(id: ID!): User
  users(first: Int, after: String): [User!]!
  search(text: String!, limit: Int): [User!]!
}

type User {
  name: String!
}
```

```elm
import Api.Object.User as User
import Api.Query as Query
import Api.Scalar exposing (Id(..))
import Graphql.Operation exposing (RootQuery)
import Graphql.OptionalArgument exposing (OptionalArgument(..))
import Graphql.SelectionSet exposing (SelectionSet)


ada : SelectionSet (Maybe String) RootQuery
ada =
    Query.user { id = Id "1" } User.name


firstTen : SelectionSet (List String) RootQuery
firstTen =
    Query.users (\optionals -> { optionals | first = Present 10 }) User.name


search : SelectionSet (List String) RootQuery
search =
    Query.search (\optionals -> { optionals | limit = Present 5 }) { text = "ada" } User.name
```

`OptionalArgument` has three values, because GraphQL tells apart an argument
that is missing from one that is null:

| Value       | What the query sends   |
| ----------- | ---------------------- |
| `Present x` | the argument, with `x` |
| `Absent`    | nothing                |
| `Null`      | the argument, as null  |

Pass `identity` when you set no optional argument, as in
`Query.users identity User.name`.

Some servers reject a query without one of the optional arguments, for example
"give `first` or `last`". The schema cannot say so, so the code compiles and
the server answers with an error.

## Lists and non-null

A nullable type is a `Maybe`, a list is a `List`, and the two combine in the
order of the schema:

| GraphQL type | Elm type              |
| ------------ | --------------------- |
| `String!`    | `String`              |
| `String`     | `Maybe String`        |
| `[String!]!` | `List String`         |
| `[String]!`  | `List (Maybe String)` |
| `[String!]`  | `Maybe (List String)` |

When you know that a nullable field always has a value,
`SelectionSet.nonNullOrFail` removes the `Maybe`, and
`SelectionSet.nonNullElementsOrFail` removes it from the items of a list. If the
server sends null anyway, the whole response fails to decode.

```graphql schema
type Query {
  tags: [String]!
  motto: String
}
```

```elm
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


tags : SelectionSet (List String) RootQuery
tags =
    Query.tags |> SelectionSet.nonNullElementsOrFail


motto : SelectionSet String RootQuery
motto =
    Query.motto |> SelectionSet.map (Maybe.withDefault "")
```

GraphQL does not allow a selection that goes on without end, so there is no way
to select a recursive structure, such as comments with replies, to any depth.
Write a selection set for a fixed depth instead.

## Scalars

The built-in scalars `Int`, `Float`, `String` and `Boolean` are the Elm types
of the same name. `ID` and each custom scalar get a type in `Api.Scalar` that
wraps a `String`, such as `Id` or `DateTime`, so that the compiler keeps them
apart from other strings. The fields use the types of `Api.ScalarCodecs`, which
by default are the same types.

```graphql schema
scalar DateTime

type Query {
  now: DateTime!
}
```

```elm
import Api.Query as Query
import Api.Scalar exposing (DateTime(..))
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


now : SelectionSet String RootQuery
now =
    Query.now |> SelectionSet.map (\(DateTime raw) -> raw)
```

To decode a scalar into a type of your own, such as `Time.Posix`, follow
[Decode custom scalars](../how-to/decode-custom-scalars.md).

## Enums

Each enum gets a module with a custom type, with one constructor for each value,
in the order of the schema. The module also has:

- `list`, every value;
- `decoder`, the JSON decoder of a value;
- `toString`, the value as the schema writes it;
- `fromString`, the opposite, which gives `Nothing` for an unknown value.

```graphql schema
type Query {
  role: Role!
}

enum Role {
  ADMIN
  EDITOR
  READ_ONLY
}
```

```elm
import Api.Enum.Role exposing (Role(..))
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


canEdit : SelectionSet Bool RootQuery
canEdit =
    Query.role
        |> SelectionSet.map
            (\role ->
                case role of
                    Admin ->
                        True

                    Editor ->
                        True

                    ReadOnly ->
                        False
            )
```

If the server sends a value that the code does not know, because the schema got
a new value after you generated the code, the response fails to decode.
[Regenerate the code](../how-to/regenerate.md) after the schema changes.

## Input objects

An input object is a record in `Api.InputObject`, with a field for each input
field. A required field holds its value, and an optional one an
`OptionalArgument`. `build<Name>` takes the required fields and a function that
sets the optional ones, as for arguments.

```graphql schema
type Query {
  posts(filter: PostFilter): [Post!]!
}

input PostFilter {
  author: ID!
  published: Boolean
}

type Post {
  title: String!
}
```

```elm
import Api.InputObject exposing (buildPostFilter)
import Api.Object.Post as Post
import Api.Query as Query
import Api.Scalar exposing (Id(..))
import Graphql.Operation exposing (RootQuery)
import Graphql.OptionalArgument exposing (OptionalArgument(..))
import Graphql.SelectionSet exposing (SelectionSet)


published : SelectionSet (List String) RootQuery
published =
    Query.posts
        (\optionals ->
            { optionals
                | filter =
                    Present
                        (buildPostFilter { author = Id "ada" }
                            (\fields -> { fields | published = Present True })
                        )
            }
        )
        Post.title
```

An input object that contains itself, directly or through other input objects,
cannot be a type alias in Elm. It is a custom type that wraps the record, such as
`type Comment = Comment CommentRaw`, and `build<Name>` builds it as well.

### Input objects with @oneOf

An input object with
[`@oneOf`](https://spec.graphql.org/draft/#sec-OneOf-Input-Objects) takes
exactly one of its fields. It is a custom type with one constructor for each
field, named after the input object and the field with an underscore between
them. The constructor takes the value of the field, so the compiler rejects a
value with no field or with two.

```graphql schema
type Query {
  user(by: UserBy!): User!
}

input UserBy @oneOf {
  id: ID
  email: String
  membership: Membership
}

input Membership {
  organization: ID!
  number: Int!
}

type User {
  name: String!
}
```

```elm
import Api.InputObject exposing (UserBy(..))
import Api.Object.User as User
import Api.Query as Query
import Api.Scalar exposing (Id(..))
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet exposing (SelectionSet)


nameByEmail : SelectionSet String RootQuery
nameByEmail =
    Query.user { by = UserBy_Email "ada@example.com" } User.name


nameByMembership : SelectionSet String RootQuery
nameByMembership =
    Query.user { by = UserBy_Membership { organization = Id "acme", number = 42 } } User.name
```

These send `user(by: {email: "ada@example.com"})` and
`user(by: {membership: {organization: "acme", number: 42}})`.

- GraphQL does not accept null for the field you set, so a constructor takes a
  plain value and not a `Maybe`. The items of a list can still be null, as in
  `[Just "a", Nothing]` for `[String]`.
- The custom type also breaks the loop of an input object that contains itself
  through a `@oneOf` input object. Such an input object is a plain record.
- When an input object has the name of a constructor, such as `UserBy_Email`,
  [Names](names.md#constructors-of-oneof-input-objects) says what changes.

The command knows which input objects have `@oneOf` from the schema. A schema
file always says it. An introspection file says it only if its query asked for
`isOneOf`, as [the introspection query of this repository](../introspection-query.gql)
does, and with a URL the command asks the server for it. With
`--one-of-as-records`, every input object is a record, as in the original
`dillonkearns/elm-graphql`.

## Interfaces

An interface has a type in `Api.Interface` and a module with its fields, which
any type that implements it has. `fragments` selects the fields of each
implementing type, in a record with one field for each of them, `on<Type>`.
`maybeFragments` gives a record where every selection is `Nothing`, to set only
some of them.

```graphql schema
type Query {
  hero: Character!
}

interface Character {
  name: String!
}

type Human implements Character {
  name: String!
  homePlanet: String
}

type Droid implements Character {
  name: String!
  primaryFunction: String
}
```

```elm
import Api.Interface
import Api.Interface.Character as Character
import Api.Object.Droid as Droid
import Api.Object.Human as Human
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


type Details
    = Human (Maybe String)
    | Droid (Maybe String)


type alias Hero =
    { name : String
    , details : Details
    }


hero : SelectionSet Hero RootQuery
hero =
    Query.hero character


character : SelectionSet Hero Api.Interface.Character
character =
    SelectionSet.map2 Hero
        Character.name
        (Character.fragments
            { onHuman = SelectionSet.map Human Human.homePlanet
            , onDroid = SelectionSet.map Droid Droid.primaryFunction
            }
        )
```

The record of `fragments` has a field for every type that implements the
interface, so adding a type to the schema stops the code from compiling until
you handle it. An interface that no type implements has only its fields.

There is no `__typename` field to select. To know which type the server sent,
give each fragment a value with `SelectionSet.succeed`: the library asks for
`__typename` and picks the fragment for you.

```elm continued
type Kind
    = HumanKind
    | DroidKind


kind : SelectionSet Kind Api.Interface.Character
kind =
    Character.fragments
        { onHuman = SelectionSet.succeed HumanKind
        , onDroid = SelectionSet.succeed DroidKind
        }
```

## Unions

A union has a type in `Api.Union`, and a module with `fragments` and
`maybeFragments`, as for an interface. A union has no fields of its own.

```graphql schema
type Query {
  search(text: String!): [SearchResult!]!
}

union SearchResult = User | Post

type User {
  name: String!
}

type Post {
  title: String!
}
```

```elm
import Api.Object.Post as Post
import Api.Object.User as User
import Api.Query as Query
import Api.Union
import Api.Union.SearchResult as SearchResult
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


type Result
    = UserResult String
    | PostResult String


search : SelectionSet (List Result) RootQuery
search =
    Query.search { text = "elm" } result


result : SelectionSet Result Api.Union.SearchResult
result =
    SearchResult.fragments
        { onUser = SelectionSet.map UserResult User.name
        , onPost = SelectionSet.map PostResult Post.title
        }
```

As for an interface, `SelectionSet.succeed` in a fragment tells the types
apart without selecting any field.

## Directives

The command reads two directives of the schema:

| Directive     | What the command does                                                                                                                  |
| ------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| `@deprecated` | Generates the field or the enum value with its reason in the documentation. With a URL and `--exclude-deprecated`, it leaves them out. |
| `@oneOf`      | Generates a custom type for the input object, see [Input objects with @oneOf](#input-objects-with-oneof).                              |

The command ignores the other directives of the schema, and the generated code
cannot add directives such as `@include` or `@skip` to a query. Use Elm instead:
build a different selection set for each case.

## Not supported

These parts of GraphQL, and of common servers, have no generated code:

| What                              | What to do instead                                                                                                                                      |
| --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Default values of arguments       | Pass the value. The argument is required in Elm, see [Arguments](#arguments).                                                                           |
| `@include`, `@skip`               | Build a different selection set for each case.                                                                                                          |
| `@defer`, `@stream`               | Send separate queries.                                                                                                                                  |
| File uploads (multipart requests) | Upload the file with `elm/http`, outside GraphQL, or with a mutation that takes a URL.                                                                  |
| Variables                         | The values of the arguments go into the text of the query. See [Selection sets](../explanation/selection-sets.md#variables-are-arguments-of-functions). |
| `__typename`                      | Use `SelectionSet.succeed` in the fragments of an interface or a union, see [Interfaces](#interfaces).                                                  |

[Back to the documentation](../README.md)
