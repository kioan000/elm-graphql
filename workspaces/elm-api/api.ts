// Runs the Elm program in src/ from Node:
//
// - `elmApi(folder)`: the public API of the Elm modules in a folder, as sorted
//   lines of text (see src/ElmApi.elm for what a line holds);
// - `elmDifferences(expected, actual)`: whether the Elm modules of two folders
//   are the same program (see src/ElmApi/Compare.elm), as a list of
//   differences, empty when they are.
//
// The program is compiled once, into dist/elm-api.cjs, the first time that
// `elmApi` runs in a process.

import { mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { join, resolve } from 'node:path'
import { CliError } from '@elm-toolkit/cli-lib'
import { CompileError, compileToString } from '@elm-toolkit/node-elm-compiler/result-api'
import { elmBinary } from '../../scripts/tools.ts'

const here = import.meta.dirname

export type SourceFile = { path: string; source: string }

type Flags = {
  actual: SourceFile[]
  command: 'api' | 'compare'
  documentation: boolean
  expected: SourceFile[]
  known: SourceFile[]
}

type ElmApiProgram = {
  ElmApi: {
    Worker: {
      init(options: { flags: Flags }): {
        ports: {
          failed: { subscribe(callback: (errors: string[]) => void): void }
          succeeded: { subscribe(callback: (lines: string[]) => void): void }
        }
      }
    }
  }
}

let program: ElmApiProgram | undefined

async function load(): Promise<ElmApiProgram> {
  if (program === undefined) {
    const compiled = await compileToString('src/ElmApi/Worker.elm', { cwd: here, optimize: true, pathToElm: elmBinary })
    if (compiled.type_ === 'Err') {
      CliError.print(CompileError.title(compiled.error), CompileError.toCliError(compiled.error))
      throw new Error('Could not compile the Elm program of workspaces/elm-api.')
    }
    const file = resolve(here, 'dist/elm-api.cjs')
    mkdirSync(resolve(here, 'dist'), { recursive: true })
    writeFileSync(file, compiled.value.javascript)
    // Elm compiles to a script that sets `this.Elm`. Loaded with require, `this` is
    // the exports object of the module.
    program = (createRequire(import.meta.url)(file) as { Elm: ElmApiProgram }).Elm
  }
  return program
}

/**
 * The .elm files under a folder, with their paths relative to it. `edit` can
 * change their text, to rename a module prefix for instance.
 */
export function elmFiles(folder: string, edit: (source: string) => string = (source) => source): SourceFile[] {
  return readdirSync(folder, { recursive: true, encoding: 'utf8' })
    .filter((file) => file.endsWith('.elm'))
    .sort()
    .map((file) => ({ path: file, source: edit(readFileSync(join(folder, file), 'utf8')) }))
}

/** Runs the program with the flags; resolves with the lines of `succeeded`, or with the errors of `failed`. */
async function run(flags: Flags): Promise<{ errors: string[]; lines: string[] }> {
  const { Worker } = (await load()).ElmApi
  return new Promise((done) => {
    const app = Worker.init({ flags })
    app.ports.succeeded.subscribe((lines) => done({ errors: [], lines }))
    app.ports.failed.subscribe((errors) => done({ errors, lines: [] }))
  })
}

/** The API lines of the Elm modules under `folder`. Throws when a file cannot be read. */
export async function elmApi(folder: string): Promise<string[]> {
  const { errors, lines } = await run({
    actual: [],
    command: 'api',
    documentation: true,
    expected: elmFiles(folder),
    known: [],
  })
  if (errors.length > 0) {
    throw new Error(`Could not read the API of ${folder}:\n${errors.join('\n')}`)
  }
  return lines
}

/**
 * The differences between two sets of Elm modules, matched by module name:
 * empty when they are the same program. `known` are modules that the code
 * imports, such as those of a library: they only tell the constructors of their
 * custom types. With `documentation: false`, documentation comments do not
 * count: elm-format rewrites their Markdown.
 */
export async function elmDifferences(
  expected: SourceFile[],
  actual: SourceFile[],
  { documentation = true, known = [] }: { documentation?: boolean; known?: SourceFile[] } = {}
): Promise<string[]> {
  return (await run({ actual, command: 'compare', documentation, expected, known })).errors
}
