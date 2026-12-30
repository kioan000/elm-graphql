// Tests of the result API, dist/result-api.js, which the command is built on.
// They check the `type_` of each error and the facts it carries, where the tests
// of cli.test.ts check the text that the command prints.
//
// Run them with `yarn test:cli` in workspaces/cli, which builds the command first.

import assert from 'node:assert/strict'
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { after, before, describe, test } from 'node:test'
import { pathToFileURL } from 'node:url'
import { root, toolsEnv } from '../../../scripts/tools.ts'
import type * as ResultApi from '../node/result-api.ts'

const sdlSchema = resolve(root, 'workspaces/cli/reproducing-issues/schema.graphql')
const starWarsIntrospection = resolve(root, 'workspaces/examples/starwars-schema.json')
const elmFormat = resolve(root, 'node_modules/.bin/elm-format')

let api: typeof ResultApi
let workspace: string
let count = 0

/** A new empty folder for one test. */
function folder(): string {
  count += 1
  const path = join(workspace, `t${count}`)
  mkdirSync(path)
  return path
}

before(async () => {
  const built = resolve(root, 'workspaces/cli/dist/result-api.js')
  assert.ok(existsSync(built), `${built} is missing: run yarn build first`)
  api = (await import(pathToFileURL(built).href)) as typeof ResultApi
  workspace = mkdtempSync(join(tmpdir(), 'elm-graphql-api-'))
  process.env.PATH = toolsEnv.PATH
})

after(() => rmSync(workspace, { recursive: true, force: true }))

/** The error of a result that must have failed. */
function errorOf<A>(result: { type_: 'Ok'; value: A } | { type_: 'Err'; error: ResultApi.GenerateError }) {
  assert.equal(result.type_, 'Err')
  return (result as { error: ResultApi.GenerateError }).error
}

describe('generate', { concurrency: true }, () => {
  test('writes the modules under the base, and returns them', async () => {
    const cwd = folder()
    const result = await api.generate({
      cwd,
      schema: { file: sdlSchema, type_: 'SchemaFile' },
      pathToElmFormat: elmFormat,
    })
    assert.equal(result.type_, 'Ok')
    const { files, folder: written } = (result as { value: ResultApi.Generated }).value
    assert.equal(written, join(cwd, 'src/Api'))
    assert.ok(files.includes(join(cwd, 'src/Api/Query.elm')))
    assert.ok(files.includes(join(cwd, 'src/Api/elm-graphql-metadata.json')))
    assert.match(readFileSync(join(cwd, 'src/Api/Query.elm'), 'utf8'), /^-- Do not manually edit this file/)
  })

  test('a relative file starts from cwd', async () => {
    const cwd = folder()
    writeFileSync(join(cwd, 'schema.graphql'), readFileSync(sdlSchema))
    const result = await api.generate({
      cwd,
      elmFormat: false,
      schema: { file: 'schema.graphql', type_: 'SchemaFile' },
    })
    assert.equal(result.type_, 'Ok')
  })

  test('a missing file is SchemaFileNotFound', async () => {
    const cwd = folder()
    const error = errorOf(await api.generate({ cwd, schema: { file: 'missing.json', type_: 'IntrospectionFile' } }))
    assert.deepEqual(error, { file: join(cwd, 'missing.json'), type_: 'SchemaFileNotFound' })
  })

  test('an introspection file that is not JSON is IntrospectionFileNotJson', async () => {
    const cwd = folder()
    writeFileSync(join(cwd, 'schema.json'), '{ not json')
    const error = errorOf(await api.generate({ cwd, schema: { file: 'schema.json', type_: 'IntrospectionFile' } }))
    assert.equal(error.type_, 'IntrospectionFileNotJson')
  })

  test('a schema that graphql-js refuses is SchemaFileInvalid', async () => {
    const cwd = folder()
    writeFileSync(join(cwd, 'schema.graphql'), 'type Query {')
    const error = errorOf(await api.generate({ cwd, schema: { file: 'schema.graphql', type_: 'SchemaFile' } }))
    assert.equal(error.type_, 'SchemaFileInvalid')
  })

  test('JSON that is not an introspection result is InvalidIntrospection', async () => {
    const cwd = folder()
    writeFileSync(join(cwd, 'schema.json'), '{"hello": "world"}')
    const error = errorOf(await api.generate({ cwd, schema: { file: 'schema.json', type_: 'IntrospectionFile' } }))
    assert.equal(error.type_, 'InvalidIntrospection')
  })

  test('an Elm file the command did not write is NonGeneratedFiles, and stays', async () => {
    const cwd = folder()
    mkdirSync(join(cwd, 'src/Api'), { recursive: true })
    writeFileSync(join(cwd, 'src/Api/Mine.elm'), 'module Api.Mine exposing (x)\n')
    const error = errorOf(await api.generate({ cwd, schema: { file: sdlSchema, type_: 'SchemaFile' } }))
    assert.deepEqual(error, {
      files: [join(cwd, 'src/Api/Mine.elm')],
      folder: join(cwd, 'src/Api'),
      type_: 'NonGeneratedFiles',
    })
    assert.ok(existsSync(join(cwd, 'src/Api/Mine.elm')))
  })

  test('an unreachable server is ServerUnreachable', async () => {
    const error = errorOf(
      await api.generate({ cwd: folder(), schema: { type_: 'Url', url: 'http://127.0.0.1:1/graphql' } })
    )
    assert.equal(error.type_, 'ServerUnreachable')
  })

  test('an elm-format that does not exist is ElmFormatFailed', async () => {
    const error = errorOf(
      await api.generate({
        cwd: folder(),
        pathToElmFormat: 'no-such-elm-format',
        schema: { file: sdlSchema, type_: 'SchemaFile' },
      })
    )
    assert.equal(error.type_, 'ElmFormatFailed')
  })

  test('scalar codecs that do not compile are ScalarCodecsInvalid, with the error of Elm', async () => {
    const error = errorOf(
      await api.generate({
        cwd: folder(),
        elmFormat: false,
        scalarCodecs: ['MyCodecs'],
        schema: { file: starWarsIntrospection, type_: 'IntrospectionFile' },
      })
    )
    assert.equal(error.type_, 'ScalarCodecsInvalid')
    assert.equal(error.type_ === 'ScalarCodecsInvalid' && error.compileError.type_, 'CompileFailed')
  })

  test('every error has a title and a message', async () => {
    const error = errorOf(
      await api.generate({ cwd: folder(), schema: { file: 'missing.graphql', type_: 'SchemaFile' } })
    )
    assert.equal(api.GenerateError.title(error), 'schema file not found')
    assert.match(api.GenerateError.toCliError(error).summary, /missing\.graphql$/)
  })
})

describe('readSchema and generateModules', () => {
  test('generate the modules in memory, without writing them', async () => {
    const schema = await api.readSchema({ file: sdlSchema, type_: 'SchemaFile' })
    assert.equal(schema.type_, 'Ok')
    const modules = await api.generateModules((schema as { value: unknown }).value, { base: ['My', 'Api'] })
    assert.equal(modules.type_, 'Ok')
    const files = (modules as { value: Record<string, string> }).value
    assert.match(files['My/Api/Query.elm'] ?? '', /^module My\.Api\.Query exposing/m)
  })
})
