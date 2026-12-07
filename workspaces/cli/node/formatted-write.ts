import { type SpawnSyncOptions, spawnSync } from 'node:child_process'

/**
 * Puts an argument in quotes for a Windows command line. A program there reads
 * backslashes before a quote as escapes, so they are doubled: without that, a
 * folder that ends in a backslash, such as `gen\Api\`, would reach elm-format
 * as `gen\Api"`.
 */
export const quoteWindowsArgument = (argument: string): string =>
  `"${argument.replace(/(\\*)"/g, '$1$1\\"').replace(/(\\+)$/, '$1$1')}"`

export const applyElmFormat = (fileOrFolderToFormat: string): void => {
  try {
    // On Windows, an elm-format installed by npm is a .cmd file, which only a shell
    // runs. The shell splits arguments at spaces, so they go in quotes there.
    const useShell = process.platform === 'win32'
    const args = ['--elm-version', '0.19', '--yes', fileOrFolderToFormat]
    // elm-format writes its errors to stderr, which goes straight to the terminal.
    const options: SpawnSyncOptions = { stdio: ['ignore', 'ignore', 'inherit'] }
    const result = useShell
      ? spawnSync(['elm-format', ...args.map(quoteWindowsArgument)].join(' '), { ...options, shell: true })
      : spawnSync('elm-format', args, options)
    if (result.status !== 0) {
      const message =
        'Unable to run elm-format. Please ensure that elm-format is available on your PATH and try again. Or re-run using --skip-elm-format.'
      if (result.error === undefined) {
        console.error(message)
      } else {
        console.error(`${message}\n\n`, result.error)
      }
      process.exit(1)
    }
  } catch (error) {
    console.error(
      'Unable to run elm-format. Please ensure that elm-format is available on your PATH and try again. Or re-run using --skip-elm-format.\n\n',
      error
    )
    process.exit(1)
  }
}
