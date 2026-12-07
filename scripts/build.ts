// Builds the elm-graphql command into dist/.
//
// 1. Writes generator/node/versions.ts from package.json and elm.json: the
//    command reports the versions of the npm package and of the Elm package it
//    targets.
// 2. Compiles the Elm generator, generator/src/Main.elm, with --optimize into
//    dist/elm.cjs, so the command does not compile anything when it runs.
// 3. Compiles the TypeScript of generator/node into dist/, with
//    tsconfig.build.json. dist/cli.js is the command.
//
// With --versions-only, the script does step 1 and stops. The type check needs
// that file but not the build.

import { chmodSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { CliError } from "@elm-toolkit/cli-lib";
import { CompileError, compileToString } from "@elm-toolkit/node-elm-compiler/result-api";
import { elmBinary, root, run, tscScript } from "./tools.ts";

function readVersion(file: string): string {
  const content: unknown = JSON.parse(readFileSync(resolve(root, file), "utf8"));
  if (typeof content === "object" && content !== null && "version" in content && typeof content.version === "string") {
    return content.version;
  }
  throw new Error(`${file} has no "version" field.`);
}

const npmVersion = readVersion("package.json");
const elmVersion = readVersion("elm.json");

const template = readFileSync(resolve(root, "generator/node/versions.ts.template"), "utf8");
writeFileSync(
  resolve(root, "generator/node/versions.ts"),
  template.replace("%%NPM_VERSION%%", npmVersion).replace("%%ELM_VERSION%%", elmVersion),
);
console.log(`Wrote generator/node/versions.ts with npm ${npmVersion} and elm ${elmVersion}.`);

if (!process.argv.includes("--versions-only")) {
  const dist = resolve(root, "dist");
  rmSync(dist, { recursive: true, force: true });
  mkdirSync(dist);

  const compiled = await compileToString("src/Main.elm", {
    cwd: resolve(root, "generator"),
    optimize: true,
    pathToElm: elmBinary,
  });
  if (compiled.type_ === "Err") {
    CliError.print(CompileError.title(compiled.error), CompileError.toCliError(compiled.error));
    process.exit(1);
  }
  writeFileSync(resolve(dist, "elm.cjs"), compiled.value.javascript);
  console.log("Compiled the Elm generator into dist/elm.cjs.");

  run(process.execPath, [tscScript, "-p", "tsconfig.build.json"]);
  chmodSync(resolve(dist, "cli.js"), 0o755);
  console.log("Built dist/cli.js.");
}
