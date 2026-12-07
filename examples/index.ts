// The page of the examples. Without a hash in the URL it lists them; with one,
// such as #Starwars, it starts that example. Most examples are documents that
// take over the whole page, so the page loads again to switch between them.
//
// Each example is a separate chunk: webpack compiles it with
// @elm-toolkit/webpack-elm-loader and the page loads only the one it shows.
//
// The Star Wars examples send their requests to /graphql, where a service worker
// answers with a server simulated in the browser (star-wars-worker.ts). The page
// registers the worker and waits until it handles the requests of the page
// before it starts an example.
//
// The GitHub examples call the real GitHub API, which needs a token. The list
// has a field for it; the token stays in the session storage of this tab and
// reaches the examples as a flag.

import type { ElmApp, ElmModule } from "./elm-types.ts";

type Example = {
  title: string;
  description: string;
  start: () => Promise<void>;
};

/** Starts the program of a module that has no ports, with the flags that `flags` returns. */
function startDocument(
  load: () => Promise<ElmModule>,
  moduleName: string,
  flags: () => unknown = () => undefined,
): () => Promise<void> {
  return async () => {
    const { Elm } = await load();
    Elm[moduleName]!.init({ node: mountPoint(), flags: flags() });
  };
}

const githubTokenKey = "elm-graphql-examples.github-token";

/** The flags of the GitHub examples, with the token from the list page. */
function githubFlags(): { githubToken: string } {
  let githubToken = "";
  try {
    githubToken = sessionStorage.getItem(githubTokenKey) ?? "";
  } catch {
    // Without session storage, the examples get an empty token and show the error of GitHub.
  }
  return { githubToken };
}

function mountPoint(): HTMLElement {
  const node = document.createElement("div");
  document.body.replaceChildren(node);
  return node;
}

const examples: Record<string, Example> = {
  StarChat: {
    title: "Star Chat",
    description: "A subscription and a mutation, with a server simulated in the browser.",
    start: async () => {
      const [{ Elm }, server] = await Promise.all([import("./src/StarChat.elm"), import("./star-wars-server.ts")]);
      const app: ElmApp = Elm.StarChat!.init({ node: mountPoint() });
      let connection: { drop: () => void } | null = null;
      app.ports.subscribe!.subscribe((document: unknown) => {
        connection = server.connect(String(document), {
          onStatus: (status) => app.ports.connectionChanged!.send!(status),
          onData: (result) => app.ports.gotSubscriptionData!.send!(result),
        });
      });
      app.ports.sendMutation!.subscribe(async (document: unknown) => {
        app.ports.gotMutationResponse!.send!(await server.runOperation({ query: String(document) }));
      });
      app.ports.dropConnection!.subscribe(() => connection?.drop());
      server.startChatter();
    },
  },
  Starwars: {
    title: "Star Wars",
    description: "Queries on interfaces, unions and arguments.",
    start: startDocument(() => import("./src/Starwars.elm"), "Starwars"),
  },
  SimpleMutation: {
    title: "Simple mutation",
    description: "A mutation with arguments.",
    start: startDocument(() => import("./src/SimpleMutation.elm"), "SimpleMutation"),
  },
  ExampleFromReadme: {
    title: "Example from the README",
    description: "The query of the README.",
    start: startDocument(() => import("./src/ExampleFromReadme.elm"), "ExampleFromReadme"),
  },
  Example00SingleFieldQuery: {
    title: "00 Single field query",
    description: "The smallest query.",
    start: startDocument(() => import("./src/Example00SingleFieldQuery.elm"), "Example00SingleFieldQuery"),
  },
  Example01BasicQuery: {
    title: "01 Basic query",
    description: "Objects and lists.",
    start: startDocument(() => import("./src/Example01BasicQuery.elm"), "Example01BasicQuery"),
  },
  Example02PipelineSyntax: {
    title: "02 Pipeline syntax",
    description: "Building a record with SelectionSet.with.",
    start: startDocument(() => import("./src/Example02PipelineSyntax.elm"), "Example02PipelineSyntax"),
  },
  Example03Variables: {
    title: "03 Variables",
    description: "Arguments from Elm values.",
    start: startDocument(() => import("./src/Example03Variables.elm"), "Example03Variables"),
  },
  Example04ErrorDestructuring: {
    title: "04 Error destructuring",
    description: "Reading the errors of a response.",
    start: startDocument(() => import("./src/Example04ErrorDestructuring.elm"), "Example04ErrorDestructuring"),
  },
  Example05InterfacesAndUnions: {
    title: "05 Interfaces and unions",
    description: "Fragments for each possible type.",
    start: startDocument(() => import("./src/Example05InterfacesAndUnions.elm"), "Example05InterfacesAndUnions"),
  },
  Example06Typename: {
    title: "06 Typename",
    description: "Selecting __typename.",
    start: startDocument(() => import("./src/Example06Typename.elm"), "Example06Typename"),
  },
  Example07CustomCodecs: {
    title: "07 Custom codecs",
    description: "Custom scalars decoded into Elm types.",
    start: startDocument(() => import("./src/Example07CustomCodecs.elm"), "Example07CustomCodecs"),
  },
  Example08Foldr: {
    title: "08 Foldr",
    description: "Combining a list of selection sets (GitHub API).",
    start: startDocument(() => import("./src/Example08Foldr.elm"), "Example08Foldr", githubFlags),
  },
  Example09BasicMutation: {
    title: "09 Basic mutation",
    description: "A mutation and its response.",
    start: startDocument(() => import("./src/Example09BasicMutation.elm"), "Example09BasicMutation"),
  },
  ErrorHandling: {
    title: "Error handling",
    description: "Partial data and errors.",
    start: startDocument(() => import("./src/ErrorHandling.elm"), "ErrorHandling"),
  },
  Github: {
    title: "GitHub",
    description: "A query on the GitHub API.",
    start: startDocument(() => import("./src/Github.elm"), "Github", githubFlags),
  },
  GithubPagination: {
    title: "GitHub pagination",
    description: "Loading pages of results (GitHub API).",
    start: startDocument(() => import("./src/GithubPagination.elm"), "GithubPagination", githubFlags),
  },
  MobsterQuery: {
    title: "Mobster query",
    description: "A query on the GitHub API.",
    start: startDocument(() => import("./src/MobsterQuery.elm"), "MobsterQuery", githubFlags),
  },
  Complex: {
    title: "Complex",
    description: "GitHub data combined with the Elm package search.",
    start: startDocument(() => import("./complex/Main.elm"), "Main", githubFlags),
  },
};

function showList(): void {
  const list = document.createElement("ul");
  for (const [id, example] of Object.entries(examples)) {
    const item = document.createElement("li");
    const link = document.createElement("a");
    link.href = `#${id}`;
    link.textContent = example.title;
    item.append(link, ` ${example.description}`);
    list.append(item);
  }
  const heading = document.createElement("h1");
  heading.textContent = "elm-graphql examples";
  document.body.replaceChildren(heading, githubTokenField(), list);
}

/** A field for the GitHub token, which the GitHub examples need. */
function githubTokenField(): HTMLElement {
  const input = document.createElement("input");
  input.type = "password";
  input.autocomplete = "off";
  input.size = 44;
  input.value = githubFlags().githubToken;
  input.addEventListener("input", () => {
    try {
      sessionStorage.setItem(githubTokenKey, input.value);
    } catch {
      // Without session storage, the token cannot reach the examples.
    }
  });
  const label = document.createElement("label");
  label.append("GitHub token for the GitHub examples, kept in this tab only: ", input);
  const paragraph = document.createElement("p");
  paragraph.append(label);
  return paragraph;
}

/** Registers the service worker of the Star Wars server and waits until it controls the page. */
async function startStarWarsServer(): Promise<void> {
  const controlled = new Promise<void>((resolve) => {
    if (navigator.serviceWorker.controller !== null) {
      resolve();
    } else {
      navigator.serviceWorker.addEventListener("controllerchange", () => resolve(), { once: true });
    }
  });
  // webpack sees this URL and builds the worker as a file of its own.
  await navigator.serviceWorker.register(new URL("./star-wars-worker.ts", import.meta.url), { scope: "/" });
  await controlled;
}

window.addEventListener("hashchange", () => window.location.reload());

const example = examples[window.location.hash.slice(1)];
if (example === undefined) {
  showList();
} else {
  void startStarWarsServer().then(example.start);
}
