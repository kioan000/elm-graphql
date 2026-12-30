/**
 * Generates the Elm modules of a GraphQL schema from Node, with every failure
 * returned as a `Result` instead of printed.
 *
 * `generate` does what the `elm-graphql` command does: it reads the schema,
 * checks the folder, runs the generator, writes and formats the modules, and
 * checks the module of the scalar codecs. A failure is a `GenerateError`, a
 * value with a `type_` that a caller can inspect. `GenerateError.title` says in a
 * few words what went wrong, and `GenerateError.toCliError` turns it into a
 * message for a person.
 *
 * `readSchema` and `generateModules` are the first steps alone, for a tool that
 * wants the code without writing it.
 *
 * @packageDocumentation
 */

import { createRequire } from 'node:module'
import { isAbsolute, join, resolve } from 'node:path'
import { Result } from '@elm-toolkit/cli-lib'
import { dryCompile } from '@elm-toolkit/node-elm-compiler/result-api'
import { formatFolder } from './elm-format.ts'
import type { GenerateError } from './generate-error.ts'
import { runGenerator } from './generator.ts'
import { baseFolder, checkFolder, writeFolder } from './output-folder.ts'
import { type SchemaSource, readSchema as readSchemaFrom } from './schema.ts'

export { GenerateError } from './generate-error.ts'
export type { SchemaSource } from './schema.ts'

/** What to generate, and where. Only `schema` is required. */
export type GenerateOptions = {
  /** Where the schema comes from. A relative path of a file starts from `cwd`. */
  readonly schema: SchemaSource
  /** The module that the generated modules go under, as its parts. Defaults to `['Api']`. */
  readonly base?: ReadonlyArray<string>
  /** The folder of the generated code, relative to `cwd`. Defaults to `./src`. */
  readonly output?: string
  /** The folder that relative paths start from, and where Elm checks the scalar codecs. Defaults to the current one. */
  readonly cwd?: string
  /** Your module of the codecs of the custom scalars, as its parts, such as `['ScalarCodecs']`. */
  readonly scalarCodecs?: ReadonlyArray<string> | null
  /** Whether to compile a check of the module of `scalarCodecs`. Defaults to true. */
  readonly checkScalarCodecs?: boolean
  /** Whether to format the generated code with elm-format. Defaults to true. */
  readonly elmFormat?: boolean
  /** Whether input objects with `@oneOf` become custom types, and the query asks a server which ones have it. Defaults to true. */
  readonly oneOf?: boolean
  /** The elm binary that checks the scalar codecs. Defaults to the one of the elm package of the project, then of the one next to this command, then to `elm` on the PATH. */
  readonly pathToElm?: string
  /** The elm-format binary. Defaults to `elm-format` on the PATH. */
  readonly pathToElmFormat?: string
}

/** What a generation wrote. */
export type Generated = {
  /** The folder of the modules under the base, such as `src/Api`. */
  readonly folder: string
  /** Every file written, the modules and `elm-graphql-metadata.json`. */
  readonly files: ReadonlyArray<string>
}

/**
 * The Elm compiler of the elm package that the project in `cwd` installs, or
 * else of the one next to this command, or else `elm` on the PATH.
 * node_modules/.bin/elm is a script on Windows, and a script cannot be started
 * like a program, so this is the compiler itself, from the package for each
 * system that the elm package installs, `@elm_binaries/<platform>_<arch>`.
 */
function projectElm(cwd: string): string {
  const binary = `@elm_binaries/${process.platform}_${process.arch}/${process.platform === 'win32' ? 'elm.exe' : 'elm'}`
  for (const from of [join(cwd, 'package.json'), import.meta.url]) {
    try {
      return createRequire(createRequire(from).resolve('elm/package.json')).resolve(binary)
    } catch {
      // No elm package from there: try the next place.
    }
  }
  return 'elm'
}

/** A source of the schema with its file, if any, resolved from `cwd`. */
function resolveSource(source: SchemaSource, cwd: string): SchemaSource {
  return source.type_ === 'Url' || isAbsolute(source.file) ? source : { ...source, file: resolve(cwd, source.file) }
}

/**
 * Reads a schema, from a server or a file, as the JSON of an introspection query.
 *
 * @param source - where the schema comes from; a relative path starts from the current folder
 * @param options - with `oneOf`, the query to a server asks which input objects have `@oneOf`; defaults to true
 * @returns the introspection JSON, or why it could not be read
 */
export function readSchema(
  source: SchemaSource,
  options: { readonly oneOf?: boolean } = {}
): Promise<Result<GenerateError, unknown>> {
  return readSchemaFrom(source, options.oneOf ?? true)
}

/**
 * Generates the modules of a schema in memory, without writing or formatting them.
 *
 * @param introspection - the JSON of an introspection query, as `readSchema` returns it
 * @param options - `base`, `scalarCodecs` and `oneOf`, as in `GenerateOptions`
 * @returns the paths of the modules, such as `Api/Query.elm`, and their code, without the header
 */
export function generateModules(
  introspection: unknown,
  options: Pick<GenerateOptions, 'base' | 'oneOf' | 'scalarCodecs'> = {}
): Promise<Result<GenerateError, Record<string, string>>> {
  return runGenerator(introspection, {
    base: options.base ?? ['Api'],
    oneOf: options.oneOf ?? true,
    scalarCodecs: options.scalarCodecs ?? null,
  })
}

/**
 * Generates the modules of a schema into a folder, as the `elm-graphql` command does.
 *
 * The folder under the base, such as `src/Api`, belongs to the generated code:
 * the modules of the last generation are replaced, and the generation stops
 * before it changes anything if the folder holds Elm files that it did not write.
 *
 * @example
 *
 * Generate from a file, and report a failure
 * ```TypeScript
 *   const generateResult = await generate({ schema: { type_: 'SchemaFile', file: 'schema.graphql' } })
 *
 *   switch (generateResult.type_) {
 *     case 'Ok':
 *       return console.log(`Wrote ${generateResult.value.files.length} files.`)
 *     case 'Err':
 *       return CliError.print(GenerateError.title(generateResult.error), GenerateError.toCliError(generateResult.error))
 *   }
 * ```
 *
 * @param options - what to generate, and where
 * @returns what was written, or the first step that failed
 */
export async function generate(options: GenerateOptions): Promise<Result<GenerateError, Generated>> {
  const cwd = options.cwd ?? process.cwd()
  const base = options.base ?? ['Api']
  const output = resolve(cwd, options.output ?? './src')
  const oneOf = options.oneOf ?? true
  const scalarCodecs = options.scalarCodecs ?? null
  const folder = baseFolder(output, base)

  const checked = checkFolder(folder)
  if (checked.type_ === 'Err') {
    return Result.Err(checked.error)
  }
  const introspection = await readSchemaFrom(resolveSource(options.schema, cwd), oneOf)
  if (introspection.type_ === 'Err') {
    return Result.Err(introspection.error)
  }
  const modules = await runGenerator(introspection.value, { base, oneOf, scalarCodecs })
  if (modules.type_ === 'Err') {
    return Result.Err(modules.error)
  }
  const files = writeFolder(output, folder, modules.value)
  if (files.type_ === 'Err') {
    return Result.Err(files.error)
  }
  if (options.elmFormat ?? true) {
    const formatted = formatFolder(folder, { cwd, pathToElmFormat: options.pathToElmFormat ?? 'elm-format' })
    if (formatted.type_ === 'Err') {
      return Result.Err(formatted.error)
    }
  }
  if (scalarCodecs !== null && (options.checkScalarCodecs ?? true)) {
    const compiled = await dryCompile(resolve(folder, 'VerifyScalarCodecs.elm'), {
      cwd,
      pathToElm: options.pathToElm ?? projectElm(cwd),
    })
    if (compiled.type_ === 'Err') {
      return Result.Err({ base, compileError: compiled.error, module: scalarCodecs, type_: 'ScalarCodecsInvalid' })
    }
  }
  return Result.Ok({ files: files.value, folder })
}
