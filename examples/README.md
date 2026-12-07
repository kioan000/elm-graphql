# Examples

Programs that use the code that elm-graphql generates. Run them all from the
root of the repository:

```sh
corepack enable
yarn install
yarn examples
```

The page on http://localhost:8090 lists the examples. Each one has its own
address: `#Starwars` starts the Star Wars example, for instance. webpack builds
them with [`@elm-toolkit/webpack-elm-loader`](https://github.com/kioan000/elm-toolkit),
and a change to an Elm file reloads the page in place.

## The Star Wars server

The public Star Wars demo server is gone, so the Star Wars examples talk to a
server that runs in the browser and need no network:

- [`star-wars-server.ts`](star-wars-server.ts) runs GraphQL with graphql-js, the
  Star Wars schema of [`../schemas/starwars-schema.json`](../schemas/starwars-schema.json)
  and a few characters. It runs the real documents that elm-graphql serializes,
  so the responses have the shape that the generated decoders expect.
- [`star-wars-worker.ts`](star-wars-worker.ts) is a service worker that answers
  the HTTP requests of the examples to `/graphql` with that server. The examples
  send real requests, which show in the network panel of the browser.
- [`src/StarChat.elm`](src/StarChat.elm) is a chat that receives its messages
  through a GraphQL subscription. Elm cannot open a subscription by itself, so
  the program sends the serialized documents through ports, and
  [`index.ts`](index.ts) passes them to the same server. With a real server, a
  WebSocket client for your server-side framework takes its place.

## The folders

- `src/`: the examples, and the code generated for them in `src/Swapi` (Star
  Wars) and `src/Github` (the GitHub API). Do not edit the generated code: it
  comes from `yarn gen:starwars` and `yarn gen:github`, and `yarn test` fails
  when it differs from what the generator writes.
- `complex/`: a bigger program, with its own `elm.json`, that combines the GitHub
  API with the search of the Elm packages.
- `index.ts`, `index.html`, `webpack.config.ts`: the page that starts the examples.

The GitHub examples (`Github`, `GithubPagination`, `MobsterQuery`,
`Example08Foldr` and `complex`) call the real GitHub API, which needs a token.
Enter one in the field of the list page: it stays in the session storage of the
tab and reaches the examples as a flag. A
[fine-grained token](https://github.com/settings/personal-access-tokens) with
read access to public repositories is enough.
