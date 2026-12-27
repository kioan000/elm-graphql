// Runs commands with the Elm tools of package.json: elm and elm-format.
//
// A script started by Yarn finds them on its PATH, but one started with
// `node scripts/...` would run whatever elm or elm-format the machine has, and
// different versions of elm-format write different code. So every command here
// gets node_modules/.bin first on its PATH, and so do the programs it starts,
// such as the generator, which runs elm-format.

import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { mkdtempSync, readFileSync, rmSync } from 'node:fs'
import { createRequire } from 'node:module'
import { tmpdir } from 'node:os'
import { delimiter, join, resolve } from 'node:path'

/** The root folder of the repository. */
export const root: string = resolve(import.meta.dirname, '..')

/**
 * The Elm compiler of the elm package. node_modules/.bin/elm is a script on
 * Windows, and with Yarn 4 on every system, and a script cannot be started like
 * a program. The package takes the compiler from a package for each system,
 * @elm_binaries/<platform>_<arch>, so this is the compiler itself.
 */
export const elmBinary: string = createRequire(resolve(root, 'node_modules/elm/package.json')).resolve(
  `@elm_binaries/${process.platform}_${process.arch}/${process.platform === 'win32' ? 'elm.exe' : 'elm'}`
)

/**
 * The TypeScript compiler, a script that Node runs: node_modules/.bin/tsc is not
 * a program on Windows. This is a path because the exports of TypeScript 7 leave
 * out bin/tsc, so require.resolve does not find it.
 */
export const tscScript: string = resolve(root, 'node_modules/typescript/bin/tsc')

/** The environment of this process, with node_modules/.bin first on the PATH. */
export const toolsEnv: NodeJS.ProcessEnv = {
  ...process.env,
  PATH: [resolve(root, 'node_modules/.bin'), process.env.PATH ?? ''].join(delimiter),
}

/**
 * Runs a command in a folder, relative to the root, and shows its output.
 * Throws when the command fails.
 */
export function run(command: string, args: string[], cwd: string = '.'): void {
  execFileSync(command, args, { cwd: resolve(root, cwd), env: toolsEnv, stdio: 'inherit' })
}

/**
 * The documentation of the Elm package, workspaces/elm-library, as `elm make
 * --docs` writes it: the exposed modules, with the type of each value. Fails
 * when the package or its documentation does not compile. `use` gets the path
 * of the file, which is removed afterwards.
 */
export function withLibraryDocumentation<T>(use: (docs: string) => T): T {
  const folder = mkdtempSync(join(tmpdir(), 'elm-library-docs-'))
  try {
    const docs = join(folder, 'docs.json')
    run(elmBinary, ['make', `--docs=${docs}`], 'workspaces/elm-library')
    return use(docs)
  } finally {
    rmSync(folder, { recursive: true, force: true })
  }
}

/** The SHA-256 of a file, in hexadecimal. */
export function sha256(file: string): string {
  return createHash('sha256').update(readFileSync(file)).digest('hex')
}

/**
 * The file that holds the SHA-256 of the documentation of the Elm package that
 * the elm-codegen helpers of workspaces/cli/codegen/Gen were written from.
 */
export const libraryHelpersHash: string = resolve(root, 'workspaces/cli/codegen/elm-library.sha256')
