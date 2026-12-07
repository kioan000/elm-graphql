#!/usr/bin/env node

// The elm-graphql command.
//
// The generator is an Elm program, src/Main.elm, which the build compiles into
// elm.cjs next to this file. This module starts it with the command line, and
// does the work it asks for through its ports: getting the schema, and writing
// the generated files. See tasks.ts for that work.

import { createRequire } from "node:module";
import {
  generatedFiles,
  introspectSchemaFromFile,
  introspectSchemaFromUrl,
  schemaFromFile,
} from "./tasks.ts";
import { elmPackageVersion, npmPackageVersion } from "./versions.ts";

type Port<T> = { subscribe: (listener: (value: T) => void) => void };

type GeneratorPorts = {
  printAndExitFailure: Port<string>;
  printAndExitSuccess: Port<string>;
  exitWithError: Port<{ title: string; body: string }>;
  request: Port<Request>;
  gotSchema: { send: (introspectionJson: unknown) => void };
};

type Generator = {
  Main: {
    init: (options: { flags: { argv: string[]; versionMessage: string } }) => { ports: GeneratorPorts };
  };
};

/** The requests of the Elm program, as `request` in src/Main.elm describes them. */
type Request =
  | ({ type_: "IntrospectSchemaFromUrl" } & Parameters<typeof introspectSchemaFromUrl>[0])
  | ({ type_: "IntrospectSchemaFromFile" } & Parameters<typeof introspectSchemaFromFile>[0])
  | ({ type_: "SchemaFromFile" } & Parameters<typeof schemaFromFile>[0])
  | ({ type_: "WriteGeneratedFiles" } & Parameters<typeof generatedFiles>[0]);

/** Prints an error with its title in the style of the Elm compiler, and exits with code 1. */
function exitWithError(title: string, body: string): never {
  const header = `-- ${title.toUpperCase()} `;
  console.error(`\x1b[36m${header}${"-".repeat(Math.max(3, 80 - header.length))}\x1b[0m\n${body}`);
  process.exit(1);
}

// Elm compiles to a script that sets `this.Elm`. Loaded with require, `this` is
// the exports object of the module.
const { Elm } = createRequire(import.meta.url)("./elm.cjs") as { Elm: Generator };

const app = Elm.Main.init({
  flags: {
    // The parser shows the second item as the name of the program in its messages.
    argv: [process.argv[0] ?? "node", "elm-graphql", ...process.argv.slice(2)],
    versionMessage: `npm version ${npmPackageVersion}\nTargeting elm package dillonkearns/elm-graphql@${elmPackageVersion}`,
  },
});

app.ports.printAndExitSuccess.subscribe((message) => {
  console.log(message);
  process.exit(0);
});

app.ports.printAndExitFailure.subscribe((message) => exitWithError("Invalid CLI arguments", message.trim()));

app.ports.exitWithError.subscribe(({ title, body }) => exitWithError(title, body));

app.ports.request.subscribe((request) => {
  void handle(request).catch((error: unknown) =>
    exitWithError("Unexpected error", error instanceof Error ? (error.stack ?? error.message) : String(error))
  );
});

async function handle(request: Request): Promise<void> {
  switch (request.type_) {
    case "IntrospectSchemaFromUrl":
      app.ports.gotSchema.send(await introspectSchemaFromUrl(request));
      return;
    case "IntrospectSchemaFromFile":
      app.ports.gotSchema.send(await introspectSchemaFromFile(request));
      return;
    case "SchemaFromFile":
      app.ports.gotSchema.send(await schemaFromFile(request));
      return;
    case "WriteGeneratedFiles":
      await generatedFiles(request);
      return;
  }
}
