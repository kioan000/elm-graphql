// The error that stops the command. cli-lib prints its messages, errors
// included, on stdout, as logs of what happened, and an error there is not
// always fatal. The error that ends a run is the outcome of the command, so
// it goes to stderr, with the same colors and layout.

import { CliError } from '@elm-toolkit/cli-lib'

/**
 * Prints the error that stops the command on stderr, as `CliError.print`
 * prints it on stdout: the title on a red background, the summary, and the
 * sections. Use it only for the error that ends the run; the logs of the
 * command stay with cli-lib.
 *
 * `CliError.print` writes with `console.info`, which goes to `console.error`
 * while it prints.
 *
 * @param title - what went wrong, in a few words
 * @param error - the error, as `toCliError` describes it
 */
export function printFatalError(title: string, error: CliError): void {
  const info = console.info
  console.info = console.error
  try {
    CliError.print(title, error)
  } finally {
    console.info = info
  }
}
