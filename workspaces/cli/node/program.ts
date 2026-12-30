// The elm-graphql command: its options, read with commander, and what it does
// with them. The work is in result-api.ts, which returns every failure as a
// value; this module is the only one that prints and sets the exit code.
//
// cli.ts runs the program.

import { CliError } from '@elm-toolkit/cli-lib'
import { Command, CommanderError, InvalidArgumentError, Option } from 'commander'
import { GenerateError, type SchemaSource, generate } from './result-api.ts'
import { printFatalError } from './fatal-error.ts'
import { printGenerated } from './success.ts'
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

/** Prints the error that stops the command, on stderr, and makes the command exit with code 1. */
export function reportError(title: string, error: CliError): void {
  printFatalError(title, error)
  process.exitCode = 1
}

/** The parts of an Elm module name, such as `["My", "Api"]` for `My.Api`. */
function moduleName(value: string): string[] {
  if (!/^[A-Z][A-Za-z_]*(\.[A-Z][A-Za-z_]*)*$/.test(value)) {
    throw new InvalidArgumentError('It must be an Elm module name, such as Api or My.Api.')
  }
  return value.split('.')
}

/** Adds a header of the form `<key>: <value>`. The value is everything after the first colon. */
function header(value: string, previous: Record<string, string> | undefined): Record<string, string> {
  const colon = value.indexOf(':')
  if (colon === -1) {
    throw new InvalidArgumentError(
      'It must have the form `<key>: <value>`, such as `authorization: Bearer abcdefg1234567`.'
    )
  }
  return { ...previous, [value.slice(0, colon)]: value.slice(colon + 1).trim() }
}

/** The source of the schema that the arguments name, or why they name none or more than one. */
function schemaSource(url: string | undefined, options: Options): SchemaSource {
  const sources = [url, options.introspectionFile, options.schemaFile].filter((source) => source !== undefined)
  if (sources.length === 0) {
    program.error('the command needs a URL, --introspection-file or --schema-file', {
      code: 'elm-graphql.noSchemaSource',
    })
  }
  if (sources.length > 1) {
    program.error('the command takes only one of a URL, --introspection-file and --schema-file', {
      code: 'elm-graphql.manySchemaSources',
    })
  }
  const urlOnly = [options.excludeDeprecated && '--exclude-deprecated', options.header && '--header'].filter(Boolean)
  if (url === undefined && urlOnly.length > 0) {
    program.error(`${urlOnly.join(' and ')} only ${urlOnly.length === 1 ? 'goes' : 'go'} with a URL`, {
      code: 'elm-graphql.urlOnlyOption',
    })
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
  // The errors of the arguments reach cli.ts as a CommanderError, which
  // reportArgumentError prints as the other errors.
  .configureOutput({ outputError: () => {} })
  .exitOverride((error) => {
    throw error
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
      case 'Ok':
        return printGenerated(generated.value)
      case 'Err':
        return reportError(GenerateError.title(generated.error), GenerateError.toCliError(generated.error))
    }
  })

/** The title of an error of the arguments, by the code of commander, and its summary. */
function argumentError(code: string, message: string): { title: string; summary: string } {
  const invalid = /^option '(.+)' argument '(.*)' is invalid\.\s*(.*)$/s.exec(message)
  const missing = /^option '(.+)' argument missing$/.exec(message)
  const conflict = /^option '(\S+).*' cannot be used with option '(\S+).*'$/.exec(message)
  switch (code) {
    case 'commander.excessArguments':
      return { title: 'too many arguments', summary: message.replace(/^too many arguments\.\s*/, '') }
    case 'commander.unknownOption':
      return { title: 'unknown option', summary: message.replace(/^unknown option /, '') }
    case 'commander.optionMissingArgument':
      return { title: 'option without a value', summary: missing ? `'${missing[1]}' needs a value` : message }
    case 'commander.invalidArgument':
      return {
        title: 'invalid option value',
        summary: invalid ? `'${invalid[2]}' for '${invalid[1]}'. ${invalid[3]}` : message,
      }
    case 'commander.conflictingOption':
      return {
        title: 'conflicting options',
        summary: conflict ? `'${conflict[1]}' and '${conflict[2]}' go one at a time` : message,
      }
    case 'elm-graphql.noSchemaSource':
      return { title: 'no schema source', summary: message }
    case 'elm-graphql.manySchemaSources':
      return { title: 'too many schema sources', summary: message }
    case 'elm-graphql.urlOnlyOption':
      return { title: 'option without a URL', summary: message }
    default:
      return { title: 'invalid arguments', summary: message }
  }
}

/**
 * Prints an error of the arguments that commander reports, with a title for
 * its kind. The help and the versions end the same way, with exit code 0, and
 * have nothing to print.
 *
 * @param error - what commander threw
 */
export function reportArgumentError(error: CommanderError): void {
  if (error.exitCode === 0) {
    return
  }
  const { title, summary } = argumentError(error.code, error.message.trim().replace(/^error: /, ''))
  reportError(title, CliError.create({ solution: '`elm-graphql --help` lists the options.', summary }))
}
