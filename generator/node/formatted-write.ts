import { spawnSync } from "node:child_process";

export const applyElmFormat = (fileOrFolderToFormat: string): void => {
  try {
    // On Windows, an elm-format installed by npm is a .cmd file, which only a shell
    // runs. The shell splits arguments at spaces, so they go in quotes there.
    const useShell = process.platform === "win32";
    const args = ["--elm-version", "0.19", "--yes", fileOrFolderToFormat];
    const result = spawnSync("elm-format", useShell ? args.map((arg) => `"${arg}"`) : args, { shell: useShell });
    if (result.status !== 0) {
      if (result.error && "code" in result.error && result.error.code === "ENOENT") {
        console.error("Unable to run elm-format. Please ensure that elm-format is available on your PATH and try again. Or re-run using --skip-elm-format.");
        process.exit(1);
      } else {
        console.error("Unable to run elm-format. Please ensure that elm-format is available on your PATH and try again. Or re-run using --skip-elm-format.\n\n", result.error);
        process.exit(1);
      }
    }
  } catch (error) {
    console.error("Unable to run elm-format. Please ensure that elm-format is available on your PATH and try again. Or re-run using --skip-elm-format.\n\n", error);
    process.exit(1);
  }
};
