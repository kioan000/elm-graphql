# elm-graphql documentation

elm-graphql generates Elm code from the schema of a GraphQL API. With it you
write queries as Elm values, and the compiler checks them against the schema.
It has two parts: the command `elm-graphql`, which generates the code, and the
Elm package `dillonkearns/elm-graphql`, which the code uses. The command comes
from [a fork](../README.md#about-this-fork) of the original, and the Elm package
is the original one, version 5.0.12.

New to elm-graphql? Start with [Your first query](tutorials/your-first-query.md).

## I want to

| Task                                                            | Page                                                                       |
| --------------------------------------------------------------- | -------------------------------------------------------------------------- |
| Add elm-graphql to my project                                   | [Install elm-graphql](how-to/install.md)                                   |
| Generate the code from a running server                         | [Generate the code from a server](how-to/generate-from-a-server.md)        |
| Generate the code from a schema file or an introspection result | [Generate the code from a file](how-to/generate-from-a-file.md)            |
| Update the code after the schema changed                        | [Regenerate after the schema changes](how-to/regenerate.md)                |
| Send a query or a mutation, with headers, and handle its errors | [Send a query or a mutation](how-to/send-a-request.md)                     |
| Decode a custom scalar, such as a date, into my own type        | [Decode custom scalars](how-to/decode-custom-scalars.md)                   |
| Receive the events of a subscription                            | [Use subscriptions](how-to/use-subscriptions.md)                           |
| Move a project from `@dillonkearns/elm-graphql`                 | [Switch from dillonkearns/elm-graphql](how-to/switch-from-the-original.md) |
| Report a bug in the generated code                              | [Report a problem](how-to/report-a-problem.md)                             |
| Find out why something fails                                    | [Troubleshooting](reference/troubleshooting.md)                            |

## Reference

- [The schema in Elm](reference/schema-in-elm.md): each part of a GraphQL
  schema, from objects and arguments to input objects, interfaces and unions,
  and the Elm code that the command generates for it.
- [The elm-graphql command](reference/command.md): its options, what it writes,
  and its exit codes.
- [Names](reference/names.md): how the names of the schema become Elm names.
- [Requirements](reference/requirements.md): the versions of Node, Elm and
  the packages.
- [The documentation of the Elm package](https://package.elm-lang.org/packages/dillonkearns/elm-graphql/5.0.12/),
  on package.elm-lang.org.

## Explanation

- [Selection sets](explanation/selection-sets.md): why a query is an Elm value,
  and what replaces fragments, variables and aliases.
- [Why the types of the answers are yours](explanation/no-generated-types.md).
- [What elm-graphql does not do](explanation/compared-with-graphql-clients.md),
  compared with clients such as Apollo Client.

## Other resources

- [The examples](../workspaces/examples/README.md) of this repository, which you
  can run.
- [Type-Safe & Composable GraphQL in Elm](https://medium.com/open-graphql/type-safe-composable-graphql-in-elm-b3378cc8d021),
  by the original author of elm-graphql.
- [Types Without Borders](https://www.youtube.com/watch?v=memIRXFSNkU), a talk
  at Elm Conf 2018 about the ideas behind elm-graphql.
- [The scalar codecs tutorial](https://incrementalelm.com/scalar-codecs-tutorial),
  a 10-minute video.
- [The changelog](../CHANGELOG.md), and [CONTRIBUTING.md](../CONTRIBUTING.md) for
  people who change this repository.
