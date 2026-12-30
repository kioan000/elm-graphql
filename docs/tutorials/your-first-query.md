# Your first query

In this tutorial you build a small Elm program that asks a public GraphQL API
for a country, and shows its name, flag, continent and capital. On the way you
generate the code for a schema, write a selection set, send it, and see the
compiler catch a mistake in a query. It takes about fifteen minutes.

The API is [Countries](https://countries.trevorblades.com/), which needs no
account. This tutorial uses this part of its schema:

```graphql schema --base=Countries
type Query {
  country(code: ID!): Country
}

type Country {
  name(lang: String): String!
  emoji: String!
  capital: String
  continent: Continent!
}

type Continent {
  name: String!
}
```

You need Node 24, and a terminal.

## 1. Create the project

Make a folder for the project, and add Elm and the Elm packages that the
program uses:

```sh
mkdir countries
cd countries
npm init -y
npm install --save-dev elm elm-format https://github.com/kioan000/elm-graphql/releases/download/v1.0.0/kioan000-elm-graphql-1.0.0.tgz
npx elm init
npx elm install dillonkearns/elm-graphql
npx elm install elm/json
npx elm install elm/http
```

The third command installs version 1.0.0 of the command. If
[the releases page](https://github.com/kioan000/elm-graphql/releases) has a
later one, put its version in the URL instead, in both places.

Answer `y` each time `elm` asks. The folder now has an `elm.json`, a
`package.json`, and an empty `src`.

## 2. Generate the code

Ask the server for its schema, and generate the Elm modules under `Countries`:

```sh
npx elm-graphql https://countries.trevorblades.com/graphql --base Countries
```

The command prints `Success!`. Open `src/Countries/Object/Country.elm`: it has
one function for each field of a country, such as `emoji` and `capital`, with
its type. `src/Countries/Query.elm` has the fields you can start a query from,
such as `country`.

## 3. Select the fields

Create `src/Main.elm`. Start with the imports, a record for what the program
shows, and the selection of a country:

```elm
module Main exposing (main)

import Browser
import Countries.Object
import Countries.Object.Continent as Continent
import Countries.Object.Country as Country
import Countries.Query as Query
import Countries.Scalar exposing (Id(..))
import Graphql.Http
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)
import Html exposing (Html)


type alias CountryInfo =
    { name : String
    , emoji : String
    , capital : Maybe String
    , continent : String
    }


countryInfo : SelectionSet CountryInfo Countries.Object.Country
countryInfo =
    SelectionSet.map4 CountryInfo
        (Country.name identity)
        Country.emoji
        Country.capital
        (Country.continent Continent.name)
```

`countryInfo` is a selection set: it says which fields of a country to ask for,
and how to decode them. `SelectionSet.map4` takes four fields and puts them into
the record `CountryInfo`, in the order of its fields. `Country` here is the
generated module of the type `Country`, imported under that name.

- `Country.name` takes `identity` because its argument `lang` is optional, and
  this program does not set it.
- `Country.capital` is a `Maybe String`, because the field is nullable in the
  schema.
- `Country.continent` takes the selection of the continent, here only its name.

## 4. Write the query

Add the query, which starts from the field `country` of the query type:

```elm continued
query : SelectionSet (Maybe CountryInfo) RootQuery
query =
    Query.country { code = Id "IT" } countryInfo
```

`code` is a required argument of type `ID`, which the generated code wraps in
the type `Id`, so that it does not mix with other strings. The result is a
`Maybe`, because the field `country` is nullable: there may be no country with
that code. The program sends this GraphQL query:

```graphql
query {
  country(code: "IT") {
    name
    emoji
    capital
    continent {
      name
    }
  }
}
```

`Graphql.Document.serializeQuery query` gives the text that the program sends,
if you want to see it.

## 5. Send it and show the answer

Add the rest of the program. `fetchCountry` turns the query into an HTTP
request and sends it, and `GotCountry` gets the decoded answer, or an error:

```elm continued
type Model
    = Loading
    | Loaded (Maybe CountryInfo)
    | Failed


type Msg
    = GotCountry (Result (Graphql.Http.Error (Maybe CountryInfo)) (Maybe CountryInfo))


main : Program () Model Msg
main =
    Browser.element
        { init = \() -> ( Loading, fetchCountry )
        , update = update
        , view = view
        , subscriptions = \_ -> Sub.none
        }


fetchCountry : Cmd Msg
fetchCountry =
    query
        |> Graphql.Http.queryRequest "https://countries.trevorblades.com/graphql"
        |> Graphql.Http.send GotCountry


update : Msg -> Model -> ( Model, Cmd Msg )
update (GotCountry result) _ =
    case result of
        Ok found ->
            ( Loaded found, Cmd.none )

        Err _ ->
            ( Failed, Cmd.none )


view : Model -> Html Msg
view model =
    case model of
        Loading ->
            Html.text "Loading..."

        Loaded (Just found) ->
            Html.text
                (found.emoji
                    ++ " "
                    ++ found.name
                    ++ ", in "
                    ++ found.continent
                    ++ ". Capital: "
                    ++ Maybe.withDefault "none" found.capital
                )

        Loaded Nothing ->
            Html.text "There is no country with this code."

        Failed ->
            Html.text "The request failed."
```

## 6. Run it

Start the development server of Elm:

```sh
npx elm reactor
```

Open http://localhost:8000/src/Main.elm. After a moment the page shows:

```text
🇮🇹 Italy, in Europe. Capital: Rome
```

Change `"IT"` to another code, such as `"JP"`, and reload the page.

## 7. Let the compiler check a query

Add a field that the schema does not have. Change the selection of the
continent to ask for its population:

```elm skip
        (Country.continent Continent.population)
```

The compiler stops, and says that `Countries.Object.Continent` does not expose
`population`. A query that the server would reject does not compile. Now try a
field that exists but has another type: put `Country.capital` where the record
expects a `String`, in place of `Country.emoji`. The compiler stops again,
because `capital` is a `Maybe String`. Undo both changes.

## What you learned

- The command turns the schema of a server into Elm modules, one for each type.
- A selection set says which fields to ask for, and what they decode to, in one
  value.
- The compiler rejects a field that does not exist, or that has a different
  type.

## Next

- [Send a query or a mutation](../how-to/send-a-request.md), with headers and
  error handling.
- [The schema in Elm](../reference/schema-in-elm.md): arguments, enums, input
  objects, interfaces, unions.
- [Selection sets](../explanation/selection-sets.md): why a query is a value, and
  what replaces fragments and variables.

[Back to the documentation](../README.md)
