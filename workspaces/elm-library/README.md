# dillonkearns/elm-graphql

[![CI](https://github.com/kioan000/elm-graphql/actions/workflows/ci.yml/badge.svg)](https://github.com/kioan000/elm-graphql/actions/workflows/ci.yml)

![elm-graphql logo](https://res.cloudinary.com/dillonkearns/image/upload/f_png,w_150,q_100/v1603750625/elm-graphql-logo.svg)

The Elm package that the code of the `elm-graphql` command uses. You do not
write decoders for your API: you select the fields you want, as in a GraphQL
query, but in Elm, and the compiler checks them against the schema. This
GraphQL query:

```graphql
query {
  human(id: "1001") {
    name
    homePlanet
  }
}
```

is this Elm code, where the modules that start with `StarWars` are generated:

```elm
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
import StarWars.Object
import StarWars.Object.Human as Human
import StarWars.Query as Query
import StarWars.Scalar exposing (Id(..))


query : SelectionSet (Maybe HumanData) RootQuery
query =
    Query.human { id = Id "1001" } humanSelection


type alias HumanData =
    { name : String
    , homePlanet : Maybe String
    }


humanSelection : SelectionSet HumanData StarWars.Object.Human
humanSelection =
    SelectionSet.map2 HumanData
        Human.name
        Human.homePlanet
```

## Documentation

[The documentation of elm-graphql](../../docs/README.md) explains how to
install it, generate the code and write queries, starting with
[Your first query](../../docs/tutorial.md). The API of each module is on
[package.elm-lang.org](https://package.elm-lang.org/packages/dillonkearns/elm-graphql/5.0.12/).

## This folder

This folder holds the source of the package, `dillonkearns/elm-graphql`
5.0.12. The fork does not publish it: a project installs the original from
package.elm-lang.org, and the code here keeps its API. `src/` holds the modules
and `tests/` their tests:

```sh
yarn workspace elm-library run test
```

[Development](../../docs/development.md) explains the rest of the repository.

## Contributors

Thank you Mario Martinez ([martimatix](https://github.com/martimatix)) for
all your feedback, the elm-format PR, and for [the incredible logo design](https://github.com/martimatix/logo-graphqelm/)!

Thank you Mike Stock ([mikeastock](https://github.com/mikeastock/)) for
setting up Travis CI!

Thanks for [the reserved words pull request](https://github.com/dillonkearns/elm-graphql/pull/41) @madsflensted!

A huge thanks to [@xtian](https://github.com/xtian) for doing the vast majority
of the [0.19 upgrade work](https://github.com/dillonkearns/elm-graphql/pull/60)! :tada:

Thank you [Josh Adams (@knewter)](https://github.com/knewter) for the code example for
Subscriptions with Elixir/Absinthe wired up through Elm ports!

Thank you [Romario](https://github.com/romariolopezc) for adding [`OptionalArgument.map`](https://github.com/dillonkearns/elm-graphql/pull/73)!

Thank you [Aaron White](https://github.com/aaronwhite) for [your pull request to improve the performance and
stability of the `elm-format` step](https://github.com/dillonkearns/elm-graphql/pull/87)! 🎉
