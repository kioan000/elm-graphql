/**
 * Prints every message that a user of the elm-graphql command can see, to read
 * them all in one place, for example after a change to a message or during a
 * review.
 *
 * The first part prints each case of `GenerateError` as the command writes it,
 * with `GenerateError.title` and `GenerateError.toCliError`, on stderr: in
 * colors in a terminal, as text in a file. Every case comes
 * from a real call of the result API in dist/: on a file, on a local server
 * that answers as a server that fails would, or on a folder that cannot be
 * written. The record of the cases has a key for each `type_`, so TypeScript
 * stops this script when a case has no example.
 *
 * The second part runs the built command, dist/cli.js, in the cases that are not
 * a `GenerateError`: a success, the help, the versions and the errors of the
 * arguments. It prints its stdout, its stderr and its exit code. Its stderr is
 * a pipe, so its errors are text, as in a log of CI.
 *
 * Run it with `yarn messages` in workspaces/cli, which builds the command first.
 * The script is not part of the package.
 *
 * @packageDocumentation
 */

import type { Result } from '@elm-toolkit/cli-lib'
import { spawnSync } from 'node:child_process'
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import type { AddressInfo } from 'node:net'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import { root, toolsEnv } from '../../../scripts/tools.ts'
import { printError } from '../node/program.ts'
import type * as ResultApi from '../node/result-api.ts'

type GenerateError = ResultApi.GenerateError

const cli = resolve(import.meta.dirname, '../dist/cli.js')
const api = (await import(
  pathToFileURL(resolve(import.meta.dirname, '../dist/result-api.js')).href
)) as typeof ResultApi
const sdlSchema = resolve(root, 'workspaces/cli/reproducing-issues/schema.graphql')
const starWarsIntrospection = resolve(root, 'workspaces/examples/starwars-schema.json')
const scratch = mkdtempSync(join(tmpdir(), 'elm-graphql-messages-'))
process.env.PATH = toolsEnv.PATH
let count = 0

/** A new empty folder, with files in it. */
function folder(files: Record<string, string> = {}): string {
  count += 1
  const path = join(scratch, `m${count}`)
  mkdirSync(path)
  for (const [file, content] of Object.entries(files)) {
    writeFileSync(join(path, file), content)
  }
  return path
}

/** A server that answers every request with the status, the type and the body of a path. */
const answers: Record<string, { status: number; type: string; body: string }> = {
  '/html': { status: 404, type: 'text/html', body: '<!DOCTYPE html>\n<html><body><h1>Not Found</h1></body></html>' },
  '/old-server': {
    status: 400,
    type: 'application/json',
    body: JSON.stringify({ errors: [{ message: 'Cannot query field "isOneOf" on type "__Type".' }] }),
  },
  '/no-introspection': {
    status: 200,
    type: 'application/json',
    body: JSON.stringify({ errors: [{ message: 'GraphQL introspection is not allowed.' }] }),
  },
}
const server = createServer((request, response) => {
  request.resume()
  request.on('end', () => {
    const answer = answers[request.url ?? ''] ?? { status: 500, type: 'text/plain', body: 'no such answer' }
    response.writeHead(answer.status, { 'content-type': answer.type }).end(answer.body)
  })
})
await new Promise<void>((listening) => server.listen(0, '127.0.0.1', listening))
const url = `http://127.0.0.1:${(server.address() as AddressInfo).port}`

/** The error of a generation that must fail. */
async function errorOf(result: Promise<Result<GenerateError, unknown>>): Promise<GenerateError> {
  const outcome = await result
  if (outcome.type_ === 'Ok') {
    throw new Error('The generation succeeded, so this case of the script is out of date.')
  }
  return outcome.error
}

const fromFile = (file: string, cwd = folder()): Promise<Result<GenerateError, unknown>> =>
  api.generate({ cwd, elmFormat: false, schema: { file, type_: 'SchemaFile' } })

/** One or more examples of each case, by its `type_`. */
const errors: { [T in GenerateError['type_']]: Record<string, () => Promise<GenerateError>> } = {
  SchemaFileNotFound: { '': () => errorOf(fromFile('schema.graphql')) },
  SchemaFileNotRead: { 'the path is a folder': () => errorOf(fromFile('.')) },
  IntrospectionFileNotJson: {
    '': () =>
      errorOf(
        api.generate({
          cwd: folder({ 'schema.json': '{ "data": ' }),
          schema: { file: 'schema.json', type_: 'IntrospectionFile' },
        })
      ),
  },
  SchemaFileInvalid: { '': () => errorOf(fromFile('schema.graphql', folder({ 'schema.graphql': 'type Query {' }))) },
  ServerUnreachable: {
    '': () => errorOf(api.generate({ cwd: folder(), schema: { type_: 'Url', url: 'http://127.0.0.1:1/graphql' } })),
  },
  AnswerNotJson: {
    'an HTML page': () => errorOf(api.generate({ cwd: folder(), schema: { type_: 'Url', url: `${url}/html` } })),
    'with --one-of-as-records': () =>
      errorOf(api.generate({ cwd: folder(), oneOf: false, schema: { type_: 'Url', url: `${url}/html` } })),
  },
  IntrospectionRejected: {
    'a server that does not know @oneOf': () =>
      errorOf(api.generate({ cwd: folder(), schema: { type_: 'Url', url: `${url}/old-server` } })),
    'introspection disabled, with --one-of-as-records': () =>
      errorOf(api.generate({ cwd: folder(), oneOf: false, schema: { type_: 'Url', url: `${url}/no-introspection` } })),
  },
  NonGeneratedFiles: {
    '': () => {
      const cwd = folder()
      mkdirSync(join(cwd, 'src/Api'), { recursive: true })
      writeFileSync(join(cwd, 'src/Api/Mine.elm'), 'module Api.Mine exposing (x)\n')
      writeFileSync(join(cwd, 'src/Api/Helpers.elm'), 'module Api.Helpers exposing (y)\n')
      return errorOf(fromFile(sdlSchema, cwd))
    },
  },
  InvalidIntrospection: {
    '': () =>
      errorOf(
        api.generate({
          cwd: folder({ 'schema.json': '{"hello": "world"}' }),
          schema: { file: 'schema.json', type_: 'IntrospectionFile' },
        })
      ),
  },
  NamesClash: {
    '': () =>
      errorOf(
        fromFile(
          'schema.graphql',
          folder({
            'schema.graphql':
              'type Query { search(input: SearchInput): String }\ninput SearchInput @oneOf { By_Id: ID }\ninput SearchInput_By @oneOf { id: ID }',
          })
        )
      ),
  },
  GeneratorRefusedFlags: {
    'a base that is not a list of strings': () =>
      api
        .readSchema({ file: sdlSchema, type_: 'SchemaFile' })
        .then((schema) =>
          errorOf(api.generateModules(schema.withDefault(null), { base: [42] as unknown as string[] }))
        ),
  },
  FilesNotWritten: {
    'the output folder is a file': () =>
      errorOf(
        api.generate({
          cwd: folder({ gen: '' }),
          output: 'gen/out',
          elmFormat: false,
          schema: { file: sdlSchema, type_: 'SchemaFile' },
        })
      ),
  },
  ElmFormatFailed: {
    'elm-format is not installed': () =>
      errorOf(
        api.generate({
          cwd: folder(),
          pathToElmFormat: 'elm-format-that-does-not-exist',
          schema: { file: sdlSchema, type_: 'SchemaFile' },
        })
      ),
  },
  ScalarCodecsInvalid: {
    'no elm.json': () =>
      errorOf(
        api.generate({
          cwd: folder(),
          elmFormat: false,
          scalarCodecs: ['MyCodecs'],
          schema: { file: starWarsIntrospection, type_: 'IntrospectionFile' },
        })
      ),
  },
}

/** The runs of the command that do not end in a `GenerateError`. */
const runs: ReadonlyArray<{ title: string; args: string[]; cwd?: string }> = [
  { title: 'success', args: ['--schema-file', sdlSchema] },
  { title: 'success, with --skip-elm-format', args: ['--schema-file', sdlSchema, '--skip-elm-format'] },
  { title: 'the versions', args: ['--version'] },
  { title: 'the help', args: ['--help'] },
  { title: 'no source of the schema', args: [] },
  {
    title: 'two sources of the schema',
    args: ['--schema-file', sdlSchema, '--introspection-file', starWarsIntrospection],
  },
  { title: 'a URL and a file', args: [`${url}/graphql`, '--schema-file', sdlSchema] },
  { title: '--header with a file', args: ['--schema-file', sdlSchema, '--header', 'authorization: Bearer abc'] },
  { title: '--header without a colon', args: [`${url}/graphql`, '--header', 'no-colon'] },
  { title: '--base that is not an Elm module name', args: ['--schema-file', sdlSchema, '--base', 'my.api'] },
  { title: '--base without a value', args: ['--schema-file', sdlSchema, '--base'] },
  { title: 'an unknown option', args: ['--schema-file', sdlSchema, '--watch'] },
  { title: 'an argument too many', args: [`${url}/graphql`, `${url}/other`] },
]

try {
  console.log('#################### Errors, as GenerateError.title and GenerateError.toCliError describe them')

  for (const [type, examples] of Object.entries(errors)) {
    for (const [name, make] of Object.entries(examples)) {
      console.log(`\n========== ${type}${name === '' ? '' : `: ${name}`}\n`)
      const error = await make()
      printError(api.GenerateError.title(error), api.GenerateError.toCliError(error))
    }
  }

  console.log('\n#################### The command, in the cases that are not a GenerateError')

  for (const { title, args } of runs) {
    console.log(`\n========== ${title}\n$ elm-graphql ${args.map((arg) => arg.replace(root, '.')).join(' ')}\n`)
    const result = spawnSync(process.execPath, [cli, ...args], { cwd: folder(), encoding: 'utf8', env: toolsEnv })
    if (result.stdout !== '') {
      console.log(`--- stdout\n${result.stdout.trimEnd()}`)
    }
    if (result.stderr !== '') {
      console.log(`--- stderr\n${result.stderr.trimEnd()}`)
    }
    console.log(`\n(exit code ${String(result.status)})`)
  }
} finally {
  server.close()
  rmSync(scratch, { force: true, recursive: true })
}
