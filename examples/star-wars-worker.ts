// A service worker that answers the GraphQL requests of the examples to
// /graphql with the simulated Star Wars server. The examples send real HTTP
// requests, which show in the network panel of the browser; only the server is
// simulated. index.ts registers this worker before it starts an example.

import { type GraphqlRequest, runOperation } from "./star-wars-server.ts";

// The examples compile with the DOM types, which have no service worker types,
// so this file names only the parts of the worker API that it uses.
type ExtendableEvent = Event & { waitUntil: (promise: Promise<unknown>) => void };
type FetchEvent = Event & { request: Request; respondWith: (response: Promise<Response>) => void };
type ServiceWorkerScope = {
  location: Location;
  skipWaiting: () => Promise<void>;
  clients: { claim: () => Promise<void> };
  addEventListener(type: "install" | "activate", listener: (event: ExtendableEvent) => void): void;
  addEventListener(type: "fetch", listener: (event: FetchEvent) => void): void;
};

const worker = self as unknown as ServiceWorkerScope;

/** The path of the endpoint, relative to the page. */
export const endpoint = "/graphql";

// Take over the open pages at once, without waiting for a reload.
worker.addEventListener("install", (event) => event.waitUntil(worker.skipWaiting()));
worker.addEventListener("activate", (event) => event.waitUntil(worker.clients.claim()));

worker.addEventListener("fetch", (event) => {
  const url = new URL(event.request.url);
  if (url.origin === worker.location.origin && url.pathname === endpoint) {
    event.respondWith(answer(event.request, url));
  }
});

/** Answers a GraphQL request sent with POST and a JSON body, or with GET and query parameters. */
async function answer(request: Request, url: URL): Promise<Response> {
  let graphqlRequest: GraphqlRequest;
  if (request.method === "POST") {
    graphqlRequest = (await request.json()) as GraphqlRequest;
  } else {
    const variables = url.searchParams.get("variables");
    graphqlRequest = {
      query: url.searchParams.get("query") ?? "",
      variables: variables === null ? null : (JSON.parse(variables) as Record<string, unknown>),
      operationName: url.searchParams.get("operationName"),
    };
  }
  const result = await runOperation(graphqlRequest);
  return new Response(JSON.stringify(result), { headers: { "content-type": "application/json" } });
}
