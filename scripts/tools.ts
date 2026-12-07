// Runs commands with the tools of elm-tooling.json.
//
// elm-tooling links elm, elm-format and elm-test-rs into node_modules/.bin, but
// Yarn does not put that folder on the PATH of its scripts. Without it, a command
// would run whatever elm or elm-format the machine has, and different versions of
// elm-format write different code. So every command here gets node_modules/.bin
// first on its PATH, and so do the programs it starts, such as the generator.

import { execFileSync } from "node:child_process";
import { delimiter, resolve } from "node:path";

/** The root folder of the repository. */
export const root: string = resolve(import.meta.dirname, "..");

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
