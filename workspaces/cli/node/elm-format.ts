// Formats the generated code with elm-format, the one that the project installs.

import { type SpawnSyncOptionsWithStringEncoding, spawnSync } from 'node:child_process'
import { Result } from '@elm-toolkit/cli-lib'
import type { GenerateError } from './generate-error.ts'

/**
 * Puts an argument in quotes for a Windows command line. A program there reads
 * backslashes before a quote as escapes, so they are doubled: without that, a
 * folder that ends in a backslash, such as `gen\Api\`, would reach elm-format
 * as `gen\Api"`. A quote inside the argument gets a backslash of its own.
 *
 * It reads the argument once, from left to right, so a long run of
 * backslashes takes no longer than any other text.
 */
export function quoteWindowsArgument(argument: string): string {
  let quoted = '"'
  let backslashes = 0
  for (const char of argument) {
    if (char === '\\') {
      backslashes += 1
    } else {
      quoted += char === '"' ? `${'\\'.repeat(backslashes * 2 + 1)}"` : `${'\\'.repeat(backslashes)}${char}`
      backslashes = 0
    }
  }
  return `${quoted}${'\\'.repeat(backslashes * 2)}"`
}

/**
 * Formats the Elm files of a folder in place.
 *
 * @param folder - the folder, absolute or relative to `cwd`
 * @param options - the folder to run in, and the elm-format to run, by default the one of the PATH
 */
export function formatFolder(
  folder: string,
  options: { cwd: string; pathToElmFormat: string }
): Result<GenerateError, null> {
  // On Windows, an elm-format installed by npm is a .cmd file, which only a shell
  // runs. The shell splits arguments at spaces, so they go in quotes there.
  const args = ['--elm-version', '0.19', '--yes', folder]
  // cmd finds a .cmd file of the PATH by its bare name. A name in quotes makes
  // that file look for its own folder in the current one, so only a path with
  // spaces goes in quotes.
  const program = /\s/.test(options.pathToElmFormat)
    ? quoteWindowsArgument(options.pathToElmFormat)
    : options.pathToElmFormat
  const spawnOptions: SpawnSyncOptionsWithStringEncoding = {
    cwd: options.cwd,
    encoding: 'utf8',
    stdio: ['ignore', 'ignore', 'pipe'],
  }
  const result =
    process.platform === 'win32'
      ? spawnSync([program, ...args.map(quoteWindowsArgument)].join(' '), {
          ...spawnOptions,
          shell: true,
        })
      : spawnSync(options.pathToElmFormat, args, spawnOptions)
  if (result.error === undefined && result.status === 0) {
    return Result.Ok(null)
  }
  return Result.Err({
    cause: result.error === undefined ? null : result.error.message,
    folder,
    output: result.stderr ?? '',
    type_: 'ElmFormatFailed',
  })
}
