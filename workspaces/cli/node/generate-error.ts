/**
 * The ways a generation can fail, as data that a caller can inspect, and their
 * conversion into a message for a person.
 *
 * Each case of `GenerateError` has a `type_` and the facts that explain it: the
 * URL that did not answer, the files that the command did not write, the
 * messages of a server or of a program. A tool can react to one case and report
 * the others. To print an error, give its `title` and the `CliError` of
 * `@elm-toolkit/cli-lib` that `toCliError` returns to `CliError.print`.
 *
 * @packageDocumentation
 */

import { CliError } from '@elm-toolkit/cli-lib'
import { CompileError } from '@elm-toolkit/node-elm-compiler/result-api'

/**
 * One failure of a generation. Read it with a `switch` on `type_`, which must
 * handle every case.
 *
 * A case that comes from an exception keeps its message in `cause`, and the
 * value itself, as JavaScript threw it, in `original`.
 *
 * @example
 *
 * React to a server that does not know `@oneOf`, and report everything else
 * ```TypeScript
 *   switch (error.type_) {
 *     case 'IntrospectionRejected':
 *       return error.oneOf ? generateAgainWithRecords() : report(error)
 *     default:
 *       return CliError.print(GenerateError.title(error), GenerateError.toCliError(error))
 *   }
 * ```
 */
export type GenerateError =
  /** The file of the schema, of either kind, does not exist. */
  | { readonly file: string; readonly type_: 'SchemaFileNotFound' }
  /** The file of the schema exists and could not be read. */
  | { readonly cause: string; readonly file: string; readonly original: unknown; readonly type_: 'SchemaFileNotRead' }
  /** The file of `--introspection-file` is not JSON. */
  | { readonly cause: string; readonly file: string; readonly type_: 'IntrospectionFileNotJson' }
  /**
   * The file of `--schema-file` is neither the JSON of an introspection query nor
   * a schema in the GraphQL schema language that graphql-js accepts.
   */
  | { readonly cause: string; readonly file: string; readonly type_: 'SchemaFileInvalid' }
  /** The request to the server failed before any answer, for example because nothing listens at the URL. */
  | { readonly cause: string; readonly original: unknown; readonly type_: 'ServerUnreachable'; readonly url: string }
  /**
   * The server answered with something other than a JSON object, such as an
   * HTML page or plain text. `text` is the start of the answer. `oneOf` is true
   * when the query asked for `isOneOf`, which a server that does not know `@oneOf` refuses.
   */
  | {
      readonly oneOf: boolean
      readonly status: number
      readonly text: string
      readonly type_: 'AnswerNotJson'
      readonly url: string
    }
  /**
   * The server answered the introspection query with errors, a status that is
   * not 2xx, or no `data`. `errors` is the `errors` of the answer, or the whole
   * answer when it has none. `oneOf` is as in `AnswerNotJson`.
   */
  | {
      readonly errors: unknown
      readonly oneOf: boolean
      readonly status: number
      readonly type_: 'IntrospectionRejected'
      readonly url: string
    }
  /**
   * The folder of the generated modules holds Elm files that the command did
   * not write. It stops before it changes anything, so they are never lost.
   */
  | { readonly files: ReadonlyArray<string>; readonly folder: string; readonly type_: 'NonGeneratedFiles' }
  /** The introspection JSON does not have the shape of an introspection result; `message` is the error of the decoder. */
  | { readonly message: string; readonly type_: 'InvalidIntrospection' }
  /**
   * Fields of input objects with `@oneOf` that would get the same constructor.
   * Each line of `clashes` names the constructor and the fields, such as
   * `Search_By_Id: By_Id of Search, and id of Search_By`.
   */
  | { readonly clashes: ReadonlyArray<string>; readonly type_: 'NamesClash' }
  /** The Elm generator refused its flags, which is a bug of the command. */
  | { readonly message: string; readonly type_: 'GeneratorRefusedFlags' }
  /** The generated files could not be written into `folder`. */
  | { readonly cause: string; readonly folder: string; readonly original: unknown; readonly type_: 'FilesNotWritten' }
  /**
   * elm-format did not format the generated code. `output` is what it wrote to
   * its standard error; `cause` is set when it did not start at all.
   */
  | {
      readonly cause: string | null
      readonly folder: string
      readonly output: string
      readonly type_: 'ElmFormatFailed'
    }
  /**
   * The module of `scalarCodecs` does not fit the schema: the check module that
   * the command generates does not compile, or Elm did not run. `compileError` says which.
   */
  | {
      readonly base: ReadonlyArray<string>
      readonly compileError: CompileError
      readonly module: ReadonlyArray<string>
      readonly type_: 'ScalarCodecsInvalid'
    }

/** The hint for a server that refused the query because it asked for `isOneOf`. */
const oneOfHint =
  'If the server does not know @oneOf, run the command again with --one-of-as-records, or update the GraphQL server so that it knows @oneOf.'

/**
 * Says in a few words what went wrong, for the first line of the message.
 *
 * @param error - the generate error
 * @returns a short sentence, such as `server not reachable`
 */
function title(error: GenerateError): string {
  switch (error.type_) {
    case 'SchemaFileNotFound':
      return 'schema file not found'
    case 'SchemaFileNotRead':
      return 'schema file not read'
    case 'IntrospectionFileNotJson':
      return 'introspection file not JSON'
    case 'SchemaFileInvalid':
      return 'schema file not valid'
    case 'ServerUnreachable':
      return 'server not reachable'
    case 'AnswerNotJson':
      return 'server answer not JSON'
    case 'IntrospectionRejected':
      return 'introspection query refused'
    case 'NonGeneratedFiles':
      return 'unknown Elm files'
    case 'InvalidIntrospection':
      return 'introspection schema not valid'
    case 'NamesClash':
      return 'naming clash'
    case 'GeneratorRefusedFlags':
      return 'unexpected error'
    case 'FilesNotWritten':
      return 'files not written'
    case 'ElmFormatFailed':
      return 'elm-format failed'
    case 'ScalarCodecsInvalid':
      return 'scalar codecs not valid'
  }
}

/**
 * Describes a generate error for a person. The summary adds the detail to the
 * `title`: the file, the URL or the folder. What happened explains it, the
 * details hold the messages of a server or of another program, and the
 * solution, when there is one, gives the next step.
 *
 * @example
 *
 * Print a server that is not running
 * ```TypeScript
 *   CliError.print(GenerateError.title(error), GenerateError.toCliError(error))
 *   // ERROR:server not reachable http://localhost:4000/graphql
 *   //
 *   //     What happened:
 *   //         The command sent the introspection query, and got no answer: connect ECONNREFUSED 127.0.0.1:4000.
 *   //
 *   //     How to fix:
 *   //         Check that the server runs, and that the URL is right.
 * ```
 *
 * @param error - the generate error
 * @returns the same error, described for a person
 */
function toCliError(error: GenerateError): CliError {
  switch (error.type_) {
    case 'SchemaFileNotFound':
      return CliError.create({
        solution: 'Check the path. A relative path starts from the folder where the command runs.',
        summary: error.file,
        whatHappened: ['The file of the schema does not exist.'],
      })
    case 'SchemaFileNotRead':
      return CliError.create({ summary: error.file, whatHappened: [error.cause] })
    case 'IntrospectionFileNotJson':
      return CliError.create({
        solution:
          'Give the JSON of an introspection query, or use --schema-file for a schema in the GraphQL schema language.',
        summary: error.file,
        whatHappened: [`The file is not JSON: ${error.cause}`],
      })
    case 'SchemaFileInvalid':
      return CliError.create({
        details: error.cause.split('\n'),
        solution: 'Fix the schema at the line and the column that graphql-js gives.',
        summary: error.file,
        whatHappened: [
          'The file is not the JSON of an introspection query, so the command read it as the GraphQL schema language, and graphql-js refused it.',
        ],
      })
    case 'ServerUnreachable':
      return CliError.create({
        solution: 'Check that the server runs, and that the URL is right.',
        summary: error.url,
        whatHappened: [`The command sent the introspection query, and got no answer: ${error.cause}.`],
      })
    case 'AnswerNotJson':
      return CliError.create({
        details: error.text.split('\n'),
        solution: `Check that the URL is the endpoint of the GraphQL server.${error.oneOf ? ` ${oneOfHint}` : ''}`,
        summary: error.url,
        whatHappened: [`The server answered with status ${error.status}, and not with a JSON object.`],
      })
    case 'IntrospectionRejected':
      return CliError.create({
        details: JSON.stringify(error.errors, null, 2).split('\n'),
        solution: error.oneOf
          ? oneOfHint
          : 'Check that the server allows introspection, and that --header sends the authorization it asks for, if any.',
        summary: error.url,
        whatHappened: [`The server answered the introspection query with status ${error.status}, and with errors.`],
      })
    case 'NonGeneratedFiles':
      return CliError.create({
        details: [...error.files],
        solution: 'Move or delete these files, then run the command again.',
        summary: `in ${error.folder}, not generated by the command`,
        whatHappened: [
          'The command found Elm files that it did not generate in the folder of the generated modules. A generation deletes every Elm file there, so the command stopped before it changed anything.',
        ],
      })
    case 'InvalidIntrospection':
      return CliError.create({
        details: error.message.split('\n'),
        solution:
          'Get the schema with the introspection query of docs/introspection-query.gql, or give the schema in the GraphQL schema language with --schema-file.',
        summary: 'the JSON is not the result of an introspection query',
        whatHappened: [
          'The generator could not read the schema. The JSON may be only a part of the result, or the tool that wrote it may have left something out.',
        ],
      })
    case 'NamesClash':
      return CliError.create({
        details: [...error.clashes],
        solution:
          'Rename one of the fields in the schema, or run the command again with --one-of-as-records to generate records.',
        summary: 'in input objects with @oneOf',
        whatHappened: [
          'Some fields of input objects with @oneOf would get the same constructor, and the generated code would not compile.',
        ],
      })
    case 'GeneratorRefusedFlags':
      return CliError.create({
        details: error.message.split('\n'),
        solution: 'Report it at https://github.com/kioan000/elm-graphql/issues, with the command you ran.',
        summary: 'the generator refused its flags',
        whatHappened: [
          'The command started the Elm generator with flags that it does not understand. This is a bug of elm-graphql.',
        ],
      })
    case 'FilesNotWritten':
      return CliError.create({ summary: error.folder, whatHappened: error.cause.split('\n') })
    case 'ElmFormatFailed':
      return CliError.create({
        details: error.output.trim() === '' ? [] : error.output.trim().split('\n'),
        solution:
          'Install elm-format in the project with `npm install --save-dev elm-format`, or run the command again with --skip-elm-format.',
        summary: error.folder,
        whatHappened: [
          error.cause === null
            ? 'elm-format did not format the generated code.'
            : `elm-format did not start: ${error.cause}.`,
        ],
      })
    case 'ScalarCodecsInvalid': {
      const module = error.module.join('.')
      const template = [...error.base, 'ScalarCodecs'].join('.')
      const compile = CompileError.toCliError(error.compileError)
      return CliError.create({
        details: compile.details,
        solution: `Copy ${template}, which the command generates, into ${module}: rename the module, and keep its types and \`codecs\`. Then run the command again.`,
        summary: module,
        whatHappened: [
          `The command generated a check of ${module}, and Elm could not compile it. The module must exist in the source-directories of elm.json, expose a type for every custom scalar of the schema, and expose \`codecs\`.`,
          ...(compile.details.length === 0
            ? [`${CompileError.title(error.compileError)}: ${compile.summary}.`, ...compile.whatHappened]
            : []),
        ],
      })
    }
  }
}

/**
 * The functions of `GenerateError`, under the same name as the type.
 */
export const GenerateError = { title, toCliError }
