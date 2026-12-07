import { spawnSync } from "node:child_process";

export const applyElmFormat = (fileOrFolderToFormat: string): void => {
  try {
    // On Windows, an elm-format installed by npm is a .cmd file, which only a shell
    // runs. The shell splits arguments at spaces, so they go in quotes there.
    const useShell = process.platform === "win32";
    const args = ["--elm-version", "0.19", "--yes", fileOrFolderToFormat];
    // elm-format writes its errors to stderr, which goes straight to the terminal.
    const result = spawnSync("elm-format", useShell ? args.map((arg) => `"${arg}"`) : args, {
      shell: useShell,
      stdio: ["ignore", "ignore", "inherit"],
    });
    if (result.status !== 0) {
      const message = "Unable to run elm-format. Please ensure that elm-format is available on your PATH and try again. Or re-run using --skip-elm-format.";
      if (result.error === undefined) {
        console.error(message);
      } else {
        console.error(`${message}\n\n`, result.error);
      }
      process.exit(1);
    }
  } catch (error) {
    console.error("Unable to run elm-format. Please ensure that elm-format is available on your PATH and try again. Or re-run using --skip-elm-format.\n\n", error);
    process.exit(1);
  }
};
