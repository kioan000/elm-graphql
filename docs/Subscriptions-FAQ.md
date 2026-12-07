## Is there an example?

Yes, see the Star Chat example: [`workspaces/examples/src/StarChat.elm`](../workspaces/examples/src/StarChat.elm) for the Elm side, and [`workspaces/examples/index.ts`](../workspaces/examples/index.ts) for the JavaScript that connects its ports. In the example the ports talk to a server simulated in the browser ([`workspaces/examples/star-wars-server.ts`](../workspaces/examples/star-wars-server.ts)). With a real server, replace that part with the WebSocket client of your server-side framework, for example Absinthe for Elixir.

## How do I connect to my GraphQL Server using a Subscription?

`Query`s and `Mutation`s in GraphQL have some standards for how to be sent (either HTTP GET or POST). However, `Subscription`s are not as standardized. The transfer protocol is completely non-standard. The handshakes and such to initialize the subscription are completely specific to each server-side GraphQL framework.

That's why even with a native `Websocket` package in Elm (which as of this writing is not available in 0.19), it's best to use Ports to offload the responsibility of doing the Subscription handshake a JavaScript snippet or package that knows about your particular framework (Elixir/Abinsthe, for example).
