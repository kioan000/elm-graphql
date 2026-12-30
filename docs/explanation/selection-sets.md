# Selection sets

A query in elm-graphql is not a string. It is a value of type
`SelectionSet decodesTo scope`, which holds two things at once: the fields to
ask for, and the decoder of the answer. You never write the query and its
decoder apart, so they cannot disagree.

## The two type variables

```elm skip
type SelectionSet decodesTo scope
```

`decodesTo` is what the answer decodes to. `User.name` is a
`SelectionSet String Api.Object.User`: it asks for `name`, and gives a `String`.
`SelectionSet.map2`, `map3` and the others combine selection sets into a
record or any other value, and the fields they ask for add up.

`scope` is where the selection can go. `User.name` has the scope
`Api.Object.User`, so it only fits where a user is selected, such as the
argument of `Query.me`. A field of the query type has the scope `RootQuery`,
and only a selection set of that scope can be sent as a query. A field in the
wrong place is a compile error, not an error of the server.

This page compiles against this schema:

```graphql schema
type Query {
  me: User!
  today: String!
}

type User {
  name: String!
}
```

```elm
import Api.Object
import Api.Object.User as User
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


name : SelectionSet String Api.Object.User
name =
    User.name


page : SelectionSet ( String, String ) RootQuery
page =
    SelectionSet.map2 Tuple.pair
        (Query.me name)
        Query.today
```

`page` asks for `me { name }` and `today` in one query, and gives a pair.

## What replaces the features of GraphQL

Because a selection set is an Elm value, the language does the work of some
features of GraphQL. Fragments are functions or constants: `name` above can be
reused in any selection of a user. The fields of an interface or a union are
the exception: `fragments` selects them, as in
[The schema in Elm](../reference/schema-in-elm.md#interfaces).

### Variables are arguments of functions

A function that takes an id and returns a selection set does the job of a query
with a variable. The library does not send GraphQL variables: it writes the
value of each argument into the text of the query, as in
`user(id: "1") { name }`. Keep in mind what that means on the server:

- each value gives a different query text, so a cache or a list of persisted
  queries keyed on the text sees a new query each time;
- the values appear wherever the server logs the text of its queries, so
  sensitive values, such as a password in a mutation, end up in those logs.

### Aliases are added for you

When one selection asks for the same field more than once, such as
`avatar(size: SMALL)` and `avatar(size: LARGE)`, GraphQL needs aliases to tell
the answers apart. The library adds them: each alias is the name of the field
followed by a number made from its arguments, such as `avatar1234567`. The
decoder reads the alias back, so you never write or see it, but the server logs
show it.

## Why not Maybe for optional arguments

An optional argument is an `OptionalArgument`, and not a `Maybe`, because
GraphQL has three cases for it: the argument is there with a value, it is not
there, or it is there with null. A server can treat the last two differently,
for example by deleting a value on null and keeping it when the argument is
missing. `Present`, `Absent` and `Null` keep them apart.

[Back to the documentation](../README.md)
