# What elm-graphql does not do

elm-graphql builds queries that the compiler checks, decodes their answers, and
sends them as HTTP requests. A GraphQL client such as Apollo Client or urql
does more: it keeps a cache, tracks the state of each request, and refetches.
elm-graphql leaves those jobs to your program, where Elm already has a way to
do them.

| A GraphQL client does                        | With elm-graphql                                                                                                                                                                                                                                                            |
| -------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Keeps a normalized cache of the answers      | There is no cache: each request goes to the server. Keep the data you need in your `Model`.                                                                                                                                                                                 |
| Tracks loading, error and data for a query   | `Graphql.Http.send` gives one `Result` when the answer arrives. Model the states with a custom type, such as `Loading`, `Loaded` and `Failed` in [the tutorial](../tutorials/your-first-query.md), or with `RemoteData` from `krisajenkins/remotedata`, as the examples do. |
| Refetches, polls, retries                    | Send the request again from `update`, or on `Time.every` to poll. `Graphql.Http.withTimeout` sets a timeout.                                                                                                                                                                |
| Batches queries                              | Each request is one query. Combine the fields of a page into one selection set, with `SelectionSet.map2` and the others, to send them in one request.                                                                                                                       |
| Updates the screen before the server answers | Change your `Model` when you send a mutation, and put it back if the mutation fails.                                                                                                                                                                                        |
| Sends persisted queries or variables         | The query is sent as text, with the values of the arguments in it. See [Selection sets](selection-sets.md#variables-are-arguments-of-functions).                                                                                                                            |
| Opens the connection of a subscription       | JavaScript opens it, and talks to your program through ports. See [Use subscriptions](../how-to/use-subscriptions.md).                                                                                                                                                      |

In exchange, a query is an Elm value, checked before the program runs: the
compiler rejects a field that the schema does not have, an argument of the
wrong type, and code that reads the answer as something it is not.

[Back to the documentation](../README.md)
