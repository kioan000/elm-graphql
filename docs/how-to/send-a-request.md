# Send a query or a mutation

Send a selection set to the server over HTTP, and get back the value it decodes
to.

## Before you start

- You [generated the code](generate-from-a-server.md) for the schema of the
  server.
- Your project has `elm/http` as a direct dependency: `elm install elm/http`.

The examples on this page use this schema:

```graphql schema
type Query {
  user(id: ID!): User
}

type Mutation {
  rename(id: ID!, name: String!): User
}

type User {
  name: String!
}
```

## Steps

1. Write the query as a selection set of scope `RootQuery`:

   ```elm
   import Api.Object.User as User
   import Api.Query as Query
   import Api.Scalar exposing (Id(..))
   import Graphql.Http
   import Graphql.Operation exposing (RootQuery)
   import Graphql.SelectionSet exposing (SelectionSet)


   query : SelectionSet (Maybe String) RootQuery
   query =
       Query.user { id = Id "1" } User.name
   ```

2. Add a message for the response. It carries a `Result` with the error of
   `Graphql.Http`, or the value that the selection set decodes to:

   ```elm continued
   type Msg
       = GotUser (Result (Graphql.Http.Error (Maybe String)) (Maybe String))
   ```

3. Turn the selection set into a request, with the URL of the server and the
   headers it needs, and send it:

   ```elm continued
   fetchUser : Cmd Msg
   fetchUser =
       query
           |> Graphql.Http.queryRequest "https://example.com/graphql"
           |> Graphql.Http.withHeader "authorization" "Bearer abc123"
           |> Graphql.Http.send GotUser
   ```

4. Handle the message in `update`:

   ```elm continued
   type alias Model =
       { name : String }


   update : Msg -> Model -> ( Model, Cmd Msg )
   update msg model =
       case msg of
           GotUser (Ok (Just name)) ->
               ( { model | name = name }, Cmd.none )

           GotUser (Ok Nothing) ->
               ( { model | name = "No such user" }, Cmd.none )

           GotUser (Err _) ->
               ( { model | name = "The request failed" }, Cmd.none )
   ```

## Result

The program sends a POST request with the query, and `update` gets the decoded
value. The value always matches the selection set: if the response does not,
the result is an error.

## Send a mutation

A mutation is a selection set of scope `RootMutation`, and goes through
`Graphql.Http.mutationRequest`:

```elm
import Api.Mutation as Mutation
import Api.Object.User as User
import Api.Scalar exposing (Id(..))
import Graphql.Http
import Graphql.Operation exposing (RootMutation)
import Graphql.SelectionSet exposing (SelectionSet)


type Msg
    = Renamed (Result (Graphql.Http.Error (Maybe String)) (Maybe String))


rename : SelectionSet (Maybe String) RootMutation
rename =
    Mutation.rename { id = Id "1", name = "Ada" } User.name


sendRename : Cmd Msg
sendRename =
    rename
        |> Graphql.Http.mutationRequest "https://example.com/graphql"
        |> Graphql.Http.send Renamed
```

## Handle the errors

`Graphql.Http.Error` has two cases:

- `GraphqlError`: the server answered with errors in the GraphQL response. It
  holds the errors, and the data that could still be decoded.
- `HttpError`: the request failed, such as a timeout, a bad status, or a
  response that does not decode.

`Graphql.Http.withSimpleHttpError` turns the HTTP error into the `Http.Error`
of `elm/http`, if the rest of your program uses that type. The
[documentation of `Graphql.Http`](https://package.elm-lang.org/packages/dillonkearns/elm-graphql/5.0.12/Graphql-Http)
lists the other options of a request, such as `withTimeout`,
`withCredentials` and `queryRequestWithHttpGet`.

## If something goes wrong

- The compiler stops with `Map.!: given key is not an element in the map`:
  `elm/http` is missing from the direct dependencies. Run
  `elm install elm/http`.
- Every request fails with `HttpError NetworkError` in the browser: the server
  does not allow requests from the origin of your page. Configure CORS on the
  server.

[Back to the documentation](../README.md)
