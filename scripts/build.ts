// Builds the elm-graphql command into dist/bundle.js.
//
// The command reports the versions of the npm package and of the Elm package it
// targets, so the build first writes them into generator/src/versions.ts, from
// package.json and elm.json. Then elm-pages bundles the generator: the Elm code
// in generator/src/Main.elm and the TypeScript in generator/custom-backend-task.ts.
//
// With --versions-only, the script writes versions.ts and stops. The type check
// needs that file but not the bundle.

import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { root, run } from "./tools.ts";

function readVersion(file: string): string {
  const content: unknown = JSON.parse(readFileSync(resolve(root, file), "utf8"));
  if (typeof content === "object" && content !== null && "version" in content && typeof content.version === "string") {
    return content.version;
  }
  throw new Error(`${file} has no "version" field.`);
}

const npmVersion = readVersion("package.json");
const elmVersion = readVersion("elm.json");

const template = readFileSync(resolve(root, "generator/src/versions.ts.template"), "utf8");
writeFileSync(
  resolve(root, "generator/src/versions.ts"),
  template.replace("%%NPM_VERSION%%", npmVersion).replace("%%ELM_VERSION%%", elmVersion),
);
console.log(`Wrote generator/src/versions.ts with npm ${npmVersion} and elm ${elmVersion}.`);

if (!process.argv.includes("--versions-only")) {
  run(
    "elm-pages",
    [
      "bundle-script",
      "--output",
      resolve(root, "dist/bundle.js"),
      resolve(root, "generator/src/Main.elm"),
      // The old build passed this through a shell, which kept the backslash and the
      // "n" as two characters, and elm-pages turns them into a line break. Keep them.
      `--set-version=npm version ${npmVersion}\\nTargeting elm package dillonkearns/elm-graphql@${elmVersion}`,
    ],
  );
  console.log("Built dist/bundle.js.");
}
