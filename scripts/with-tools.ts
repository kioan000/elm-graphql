// Runs the command in its arguments with the tools of elm-tooling.json first on
// the PATH, in the current folder. See tools.ts.
//
//     node scripts/with-tools.ts elm-format --validate src

import { execFileSync } from "node:child_process";
import { toolsEnv } from "./tools.ts";

const [command, ...args] = process.argv.slice(2);
if (command === undefined) {
  console.error("Usage: node scripts/with-tools.ts <command> [arguments...]");
  process.exit(2);
}

try {
  execFileSync(command, args, { env: toolsEnv, stdio: "inherit" });
} catch (error) {
  // The command already printed its errors. Exit with its status.
  const status = typeof error === "object" && error !== null && "status" in error ? error.status : null;
  process.exit(typeof status === "number" ? status : 1);
}
