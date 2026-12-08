#!/usr/bin/env node

// The elm-graphql command.
//
// commander reads the command line. This module then gets the schema, from a URL
// or a file, and starts the Elm generator, src/Main.elm, with it: the build
// compiles the generator into elm.cjs next to this file. The generator sends back
// the generated modules, and this module writes them. See tasks.ts for reading
// the schema and writing the files.

import { Command, InvalidArgumentError, Option } from 'commander'
import { createRequire } from 'node:module'
import { generatedFiles, introspectSchemaFromFile, introspectSchemaFromUrl, schemaFromFile } from './tasks.ts'
import { elmPackageVersion, npmPackageVersion } from './versions.ts'

type Generator = {
  Main: {
    init: (options: {
      flags: { apiSubmodule: string[]; scalarCodecsModule: string[] | null; oneOf: boolean; introspection: unknown }
    }) => {
      ports: {
        generated: { subscribe: (listener: (files: Record<string, string>) => void) => void }
        failed: { subscribe: (listener: (error: { title: string; body: string }) => void) => void }
      }
    }
  }
}

type Options = {
  introspectionFile?: string
  schemaFile?: string
  base: string[]
  output: string
  excludeDeprecated?: true
  header?: Record<string, string>
  scalarCodecs?: string[]
  skipElmFormat?: true
  skipValidation?: true
  oneOfAsRecords?: true
}

/** Prints an error with its title in the style of the Elm compiler, and exits with code 1. */
function exitWithError(title: string, body: string): never {
  const header = `-- ${title.toUpperCase()} `
  console.error(`\x1b[36m${header}${'-'.repeat(Math.max(3, 80 - header.length))}\x1b[0m\n${body}`)
  process.exit(1)
}

/** The parts of an Elm module name, such as `["My", "Api"]` for `My.Api`. */
function moduleName(value: string): string[] {
  if (!/^[A-Z][A-Za-z_]*(\.[A-Z][A-Za-z_]*)*$/.test(value)) {
    throw new InvalidArgumentError('I expected an Elm module name, such as Api or My.Api.')
  }
  return value.split('.')
}

/** Adds a header of the form `<key>: <value>`. The value is everything after the first colon. */
function header(value: string, previous: Record<string, string> | undefined): Record<string, string> {
  const colon = value.indexOf(':')
  if (colon === -1) {
    throw new InvalidArgumentError(
      `Could not parse header \`${value}\`. Must be of form \`<key>: <value>\`, for example \`authorization: Bearer abcdefg1234567\`.`
    )
  }
  return { ...previous, [value.slice(0, colon)]: value.slice(colon + 1) }
}

/** Runs the Elm generator on the introspection JSON of a schema, and returns the generated files. */
function generate(
  introspection: unknown,
  apiSubmodule: string[],
  scalarCodecsModule: string[] | null,
  oneOf: boolean
): Promise<Record<string, string>> {
  // Elm compiles to a script that sets `this.Elm`. Loaded with require, `this` is
  // the exports object of the module.
  const { Elm } = createRequire(import.meta.url)('./elm.cjs') as { Elm: Generator }
  return new Promise((resolve) => {
    const app = Elm.Main.init({ flags: { apiSubmodule, scalarCodecsModule, oneOf, introspection } })
    app.ports.generated.subscribe(resolve)
    app.ports.failed.subscribe(({ title, body }) => exitWithError(title, body))
  })
}

const program = new Command('elm-graphql')
  .description('Generates Elm modules to query a GraphQL API, from its schema.')
  .argument('[url]', 'the URL of a GraphQL server, whose schema the command asks for')
  .addOption(
    new Option('--introspection-file <file>', 'a file with the JSON result of an introspection query').conflicts(
      'schemaFile'
    )
  )
  .addOption(new Option('--schema-file <file>', 'a file with the schema in the GraphQL schema language'))
  .addOption(
    new Option('--base <module>', 'the module that the generated modules go under')
      .argParser(moduleName)
      .default(['Api'], 'Api')
  )
  .option('--output <folder>', 'the folder of the generated code', './src')
  .option('--exclude-deprecated', 'leave out deprecated fields (with a URL)')
  .option(
    '--header <header>',
    'an HTTP header for the request, as `<key>: <value>`; repeat it for more (with a URL)',
    header
  )
  .option(
    '--scalar-codecs <module>',
    'a module of yours with the codecs of the custom scalars, which the command checks',
    moduleName
  )
  .option('--skip-elm-format', 'do not format the generated code with elm-format')
  .option('--skip-validation', 'do not check the module of --scalar-codecs')
  .option(
    '--one-of-as-records',
    'write the input objects of @oneOf as records with an optional field each, as before, and not as custom types; with a URL, do not ask the server for them'
  )
  .version(
    `npm version ${npmPackageVersion}\nTargeting elm package dillonkearns/elm-graphql@${elmPackageVersion}`,
    '--version',
    'print the versions'
  )
  .helpOption('--help', 'print this help')
  .showHelpAfterError('(elm-graphql --help lists the options)')
  .action(async (url: string | undefined, options: Options) => {
    const sources = [url, options.introspectionFile, options.schemaFile].filter((source) => source !== undefined)
    if (sources.length !== 1) {
      program.error('error: give one source of the schema: a URL, --introspection-file or --schema-file')
    }
    if (url === undefined && (options.excludeDeprecated || options.header !== undefined)) {
      program.error('error: --exclude-deprecated and --header only go with a URL')
    }

    const common = {
      outputPath: options.output,
      baseModule: options.base,
      customDecodersModule: options.skipValidation ? null : (options.scalarCodecs?.join('.') ?? null),
    }
    const introspection =
      url !== undefined
        ? await introspectSchemaFromUrl({
            ...common,
            graphqlUrl: url,
            excludeDeprecated: options.excludeDeprecated ?? false,
            headers: options.header ?? {},
            oneOf: options.oneOfAsRecords !== true,
          })
        : options.introspectionFile !== undefined
          ? await introspectSchemaFromFile({ ...common, introspectionFilePath: options.introspectionFile })
          : await schemaFromFile({ ...common, schemaFilePath: options.schemaFile! })

    const files = await generate(
      introspection,
      options.base,
      options.scalarCodecs ?? null,
      options.oneOfAsRecords !== true
    )
    await generatedFiles({ ...common, generatedFile: files, skipElmFormat: options.skipElmFormat ?? false })
  })

program
  .parseAsync()
  .catch((error: unknown) =>
    exitWithError('Unexpected error', error instanceof Error ? (error.stack ?? error.message) : String(error))
  )
