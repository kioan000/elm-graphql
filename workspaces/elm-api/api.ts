// The public API of the Elm modules in a folder, as sorted lines of text, from
// the Elm program in src/ (see src/ElmApi.elm for what a line holds).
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

type SourceFile = { path: string; source: string }

type ElmApiProgram = {
  Main: {
    init(options: { flags: SourceFile[] }): {
      ports: {
        extracted: { subscribe(callback: (lines: string[]) => void): void }
        failed: { subscribe(callback: (errors: string[]) => void): void }
      }
    }
  }
}

let program: ElmApiProgram | undefined

async function load(): Promise<ElmApiProgram> {
  if (program === undefined) {
    const compiled = await compileToString('src/Main.elm', { cwd: here, optimize: true, pathToElm: elmBinary })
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

/** The .elm files under a folder, with their paths relative to it. */
function elmFiles(folder: string): SourceFile[] {
  return readdirSync(folder, { recursive: true, encoding: 'utf8' })
    .filter((file) => file.endsWith('.elm'))
    .sort()
    .map((file) => ({ path: file, source: readFileSync(join(folder, file), 'utf8') }))
}

/** The API lines of the Elm modules under `folder`. Throws when a file cannot be read. */
export async function elmApi(folder: string): Promise<string[]> {
  const { Main } = await load()
  return new Promise((done, fail) => {
    const app = Main.init({ flags: elmFiles(folder) })
    app.ports.extracted.subscribe(done)
    app.ports.failed.subscribe((errors) => {
      fail(new Error(`Could not read the API of ${folder}:\n${errors.join('\n')}`))
    })
  })
}
