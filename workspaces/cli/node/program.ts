// The elm-graphql command: its options, read with commander, and what it does
// with them. The work is in result-api.ts, which returns every failure as a
// value; this module is the only one that prints and sets the exit code.
//
// cli.ts runs the program.

import { CliError, CliSuccess } from '@elm-toolkit/cli-lib'
import { Command, InvalidArgumentError, Option } from 'commander'
import { relative } from 'node:path'
import { GenerateError, type SchemaSource, generate } from './result-api.ts'
import { elmPackageVersion, npmPackageVersion } from './versions.ts'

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

/**
 * Writes an error to stderr, and makes the command exit with code 1. The
 * messages for the user, such as the success, stay on stdout.
 */
export function reportError(title: string, error: CliError): void {
  printError(title, error)
  process.exitCode = 1
}

/**
 * Writes an error to stderr. In a terminal it has the colors of
 * `CliError.print`, which writes with `console.info`, sent to stderr while it
 * prints. In a file or a pipe it is the text of `CliError.toString`, without
 * the codes of the colors. scripts/messages.ts prints the errors with it too.
 */
export function printError(title: string, error: CliError): void {
  if (!process.stderr.isTTY) {
    console.error(`${CliError.toString(error, title)}\n`)
    return
  }
  const info = console.info
  console.info = console.error
  try {
    CliError.print(title, error)
  } finally {
    console.info = info
  }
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
      `I expected \`<key>: <value>\`, such as \`authorization: Bearer abcdefg1234567\`, and got \`${value}\`.`
    )
  }
  return { ...previous, [value.slice(0, colon)]: value.slice(colon + 1).trim() }
}

/** The source of the schema that the arguments name, or why they name none or more than one. */
function schemaSource(url: string | undefined, options: Options): SchemaSource {
  const sources = [url, options.introspectionFile, options.schemaFile].filter((source) => source !== undefined)
  if (sources.length !== 1) {
    program.error('give one source of the schema: a URL, --introspection-file or --schema-file')
  }
  const urlOnly = [options.excludeDeprecated && '--exclude-deprecated', options.header && '--header'].filter(Boolean)
  if (url === undefined && urlOnly.length > 0) {
    program.error(`${urlOnly.join(' and ')} only ${urlOnly.length === 1 ? 'goes' : 'go'} with a URL`)
  }
  if (url !== undefined) {
    return { excludeDeprecated: options.excludeDeprecated ?? false, headers: options.header ?? {}, type_: 'Url', url }
  }
  return options.introspectionFile !== undefined
    ? { file: options.introspectionFile, type_: 'IntrospectionFile' }
    : { file: options.schemaFile!, type_: 'SchemaFile' }
}

export const program: Command = new Command('elm-graphql')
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
    'generate records for the input objects with @oneOf, as before, instead of custom types; with a URL, do not ask the server which ones have it'
  )
  .version(
    `npm version ${npmPackageVersion}\nTargeting elm package dillonkearns/elm-graphql@${elmPackageVersion}`,
    '--version',
    'print the versions'
  )
  .helpOption('--help', 'print this help')
  .configureOutput({
    // commander writes "error: " and its message; the command prints it as its other errors.
    outputError: (message) =>
      reportError(
        'invalid arguments',
        CliError.create({
          solution: '`elm-graphql --help` lists the options.',
          summary: message.trim().replace(/^error: /, ''),
        })
      ),
  })
  .action(async (url: string | undefined, options: Options) => {
    const schema = schemaSource(url, options)
    const generated = await generate({
      schema,
      base: options.base,
      output: options.output,
      scalarCodecs: options.scalarCodecs ?? null,
      checkScalarCodecs: options.skipValidation !== true,
      elmFormat: options.skipElmFormat !== true,
      oneOf: options.oneOfAsRecords !== true,
    })
    switch (generated.type_) {
      case 'Ok': {
        const folder = relative(process.cwd(), generated.value.folder) || '.'
        const modules = generated.value.files.filter((file) => file.endsWith('.elm')).length
        return CliSuccess.print(
          'elm-graphql',
          CliSuccess.create({
            summary: `Generated ${modules} modules in ${folder}.`,
            whatHappened: [
              `The schema came from ${schema.type_ === 'Url' ? schema.url : schema.file}.`,
              ...(options.skipElmFormat === true ? ['The code is not formatted, because of --skip-elm-format.'] : []),
            ],
          })
        )
      }
      case 'Err':
        return reportError(GenerateError.title(generated.error), GenerateError.toCliError(generated.error))
    }
  })
