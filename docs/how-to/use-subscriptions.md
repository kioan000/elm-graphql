# Use subscriptions

Receive the events of a GraphQL subscription in your program. Elm cannot open
the connection of a subscription by itself, because servers do not agree on a
protocol, so JavaScript opens it: your program sends it the subscription
through a port, and gets each event back through another port.

## Before you start

- The schema has a subscription type, and you
  [generated the code](generate-from-a-server.md) for it.
- You know the protocol of your server, and have a JavaScript client for it.
  The examples use [graphql-ws](https://the-guild.dev/graphql/ws), which many
  servers speak.

The examples on this page use this schema:

```graphql schema
type Query {
  hello: String!
}

type Subscription {
  messageAdded: Message!
}

type Message {
  text: String!
}
```

## Steps

1. Write the subscription as a selection set of scope `RootSubscription`, and
   declare two ports: one that sends the subscription out, and one that brings
   the events in. Send the serialized subscription when the program starts, and
   decode each event with `Graphql.Document.decoder`:

   ```elm
   port module Chat exposing (Msg, init, subscriptions, update)

   import Api.Object.Message as Message
   import Api.Subscription as Subscription
   import Graphql.Document
   import Graphql.Operation exposing (RootSubscription)
   import Graphql.SelectionSet exposing (SelectionSet)
   import Json.Decode


   port subscribe : String -> Cmd msg


   port gotEvent : (Json.Decode.Value -> msg) -> Sub msg


   messageAdded : SelectionSet String RootSubscription
   messageAdded =
       Subscription.messageAdded Message.text


   type alias Model =
       { messages : List String }


   type Msg
       = GotEvent Json.Decode.Value


   init : () -> ( Model, Cmd Msg )
   init () =
       ( { messages = [] }, subscribe (Graphql.Document.serializeSubscription messageAdded) )


   update : Msg -> Model -> ( Model, Cmd Msg )
   update (GotEvent value) model =
       case Json.Decode.decodeValue (Graphql.Document.decoder messageAdded) value of
           Ok text ->
               ( { model | messages = text :: model.messages }, Cmd.none )

           Err _ ->
               ( model, Cmd.none )


   subscriptions : Model -> Sub Msg
   subscriptions _ =
       gotEvent GotEvent
   ```

2. In the JavaScript that starts your program, open the subscription with the
   client of your server, and pass each event to the port:

   ```js
   import { createClient } from 'graphql-ws'

   const client = createClient({ url: 'wss://example.com/graphql' })
   const app = Elm.Main.init({ node: document.getElementById('app') })

   app.ports.subscribe.subscribe((query) => {
     client.subscribe(
       { query },
       {
         next: (event) => app.ports.gotEvent.send(event),
         error: (error) => console.error(error),
         complete: () => {},
       }
     )
   })
   ```

## Result

Each event of the server reaches `update` as JSON, `{"data": {...}}`, and
`Graphql.Document.decoder` turns it into the value of the selection set. The
decoder reads only `data`: if an event also has `errors`, they are dropped. To
see them, decode the field `errors` of the value yourself, or log them in the
JavaScript.

To end the subscription, keep the function that `client.subscribe` returns, and
call it from a third port.

## A complete example

The Star Chat example of this repository,
[`workspaces/examples/src/StarChat.elm`](../../workspaces/examples/src/StarChat.elm),
receives its messages through a subscription and sends them with a mutation.
Its ports talk to a server simulated in the browser, in
[`index.ts`](../../workspaces/examples/index.ts). With a real server, a client
such as graphql-ws takes its place.

[Back to the documentation](../README.md)
