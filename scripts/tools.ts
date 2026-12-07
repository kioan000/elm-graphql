// Runs commands with the Elm tools of package.json: elm and elm-format.
//
// A script started by Yarn finds them on its PATH, but one started with
// `node scripts/...` would run whatever elm or elm-format the machine has, and
// different versions of elm-format write different code. So every command here
// gets node_modules/.bin first on its PATH, and so do the programs it starts,
// such as the generator, which runs elm-format.

import { execFileSync } from "node:child_process";
import { createRequire } from "node:module";
import { delimiter, resolve } from "node:path";

/** The root folder of the repository. */
export const root: string = resolve(import.meta.dirname, "..");

/**
 * The Elm compiler of the elm package. node_modules/.bin/elm is a script on
 * Windows, and with Yarn 4 on every system, and a script cannot be started like
 * a program. The package takes the compiler from a package for each system,
 * @elm_binaries/<platform>_<arch>, so this is the compiler itself.
 */
export const elmBinary: string = createRequire(resolve(root, "node_modules/elm/package.json")).resolve(
  `@elm_binaries/${process.platform}_${process.arch}/${process.platform === "win32" ? "elm.exe" : "elm"}`,
);

/** The TypeScript compiler, a script that Node runs: node_modules/.bin/tsc is not a program on Windows. */
export const tscScript: string = createRequire(import.meta.url).resolve("typescript/bin/tsc");

/** The environment of this process, with node_modules/.bin first on the PATH. */
export const toolsEnv: NodeJS.ProcessEnv = {
  ...process.env,
  PATH: [resolve(root, "node_modules/.bin"), process.env.PATH ?? ""].join(delimiter),
};

/**
 * Runs a command in a folder, relative to the root, and shows its output.
 * Throws when the command fails.
 */
export function run(command: string, args: string[], cwd: string = "."): void {
  execFileSync(command, args, { cwd: resolve(root, cwd), env: toolsEnv, stdio: "inherit" });
}
