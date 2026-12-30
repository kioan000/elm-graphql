// Runs the Elm generator, src/Main.elm, which the build compiles into elm.cjs
// next to this file. It gets the introspection JSON and the options as flags,
// and answers through a port with the generated modules or with an error.

import { createRequire } from 'node:module'
import { Result } from '@elm-toolkit/cli-lib'
import type { GenerateError } from './generate-error.ts'

type Failure = { error: 'InvalidFlags' | 'NamesClash' | 'InvalidIntrospection'; message: string }

type Generator = {
  Main: {
    init: (options: {
      flags: { apiSubmodule: string[]; scalarCodecsModule: string[] | null; oneOf: boolean; introspection: unknown }
    }) => {
      ports: {
        generated: { subscribe: (listener: (files: Record<string, string>) => void) => void }
        failed: { subscribe: (listener: (failure: Failure) => void) => void }
      }
    }
  }
}

const errorTypes = {
  InvalidFlags: 'GeneratorRefusedFlags',
  InvalidIntrospection: 'InvalidIntrospection',
} as const

/**
 * Generates the modules of a schema, without writing them.
 *
 * @param introspection - the introspection JSON of the schema
 * @param options - the modules of the base, the module of the scalar codecs, and whether input objects with `@oneOf` become custom types
 * @returns the paths of the modules, such as `Api/Query.elm`, and their code
 */
export function runGenerator(
  introspection: unknown,
  options: { base: ReadonlyArray<string>; scalarCodecs: ReadonlyArray<string> | null; oneOf: boolean }
): Promise<Result<GenerateError, Record<string, string>>> {
  // Elm compiles to a script that sets `this.Elm`. Loaded with require, `this` is
  // the exports object of the module.
  const { Elm } = createRequire(import.meta.url)('./elm.cjs') as { Elm: Generator }
  return new Promise((resolve) => {
    const app = Elm.Main.init({
      flags: {
        apiSubmodule: [...options.base],
        scalarCodecsModule: options.scalarCodecs === null ? null : [...options.scalarCodecs],
        oneOf: options.oneOf,
        introspection,
      },
    })
    app.ports.generated.subscribe((files) => resolve(Result.Ok(files)))
    app.ports.failed.subscribe(({ error, message }) =>
      resolve(
        Result.Err(
          error === 'NamesClash'
            ? { clashes: message.split('\n'), type_: 'NamesClash' }
            : { message, type_: errorTypes[error] }
        )
      )
    )
  })
}
