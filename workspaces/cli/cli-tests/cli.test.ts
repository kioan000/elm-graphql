// Tests of the elm-graphql command, dist/cli.js: which options it accepts, what
// they do, and how it fails. They describe the command from the outside, so they
// keep holding when the parsing of the options moves, for example from the Elm
// generator to commander.
//
// The tests check exit codes, the files written, and that a failure names what
// went wrong. They do not compare the wording of --help or of the errors, which
// is free to change. scripts/check-generated.ts checks the generated code itself.
//
// Run them with `yarn test:cli` in workspaces/cli, which builds the command first.

import assert from 'node:assert/strict'
import { execFile } from 'node:child_process'
import { createServer, type IncomingHttpHeaders } from 'node:http'
import type { AddressInfo } from 'node:net'
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { after, before, describe, test } from 'node:test'
import { root, toolsEnv } from '../../../scripts/tools.ts'

const cli = resolve(root, 'workspaces/cli/dist/cli.js')
const starWarsIntrospection = resolve(root, 'workspaces/examples/starwars-schema.json')
const sdlSchema = resolve(root, 'workspaces/cli/reproducing-issues/schema.graphql')
const oneOfSchema = resolve(root, 'workspaces/end-to-end/schemas/one-of.gql')

type Run = { code: number; stdout: string; stderr: string }

/** Runs the command in `cwd`, with the Elm tools of the repository on the PATH unless `path` replaces it. */
function run(args: string[], cwd: string, path: string | undefined = toolsEnv.PATH): Promise<Run> {
  return new Promise((done) => {
    execFile(
      process.execPath,
      [cli, ...args],
      { cwd, env: { ...toolsEnv, PATH: path }, maxBuffer: 16 * 1024 * 1024 },
      (error, stdout, stderr) => {
        const code = error === null ? 0 : typeof error.code === 'number' ? error.code : 1
        done({ code, stdout, stderr })
      }
    )
  })
}

/** The output of a run, for the messages of failed assertions. */
function show(result: Run): string {
  return `exit code ${result.code}\n--- stdout\n${result.stdout}\n--- stderr\n${result.stderr}`
}

function assertSuccess(result: Run): void {
  assert.equal(result.code, 0, show(result))
}

/**
 * The command failed, and its output, stdout or stderr, matches every pattern.
 * The patterns see the text without colors, with its lines joined by spaces, as
 * the messages wrap long lines.
 */
function assertFailure(result: Run, ...patterns: RegExp[]): void {
  assert.equal(result.code, 1, show(result))
  const text = (result.stdout + result.stderr).replace(/\x1b\[[0-9;]*m/g, '').replace(/\s+/g, ' ')
  for (const pattern of patterns) {
    assert.match(text, pattern, show(result))
  }
}

/** Every .elm file under a folder, with its path relative to the folder. */
function elmFiles(folder: string): string[] {
  return readdirSync(folder, { recursive: true, encoding: 'utf8' })
    .filter((file) => file.endsWith('.elm'))
    .sort()
}

let workspace: string
let count = 0

/** A new empty folder for one test. */
function folder(): string {
  count += 1
  const path = join(workspace, `t${count}`)
  mkdirSync(path)
  return path
}

before(() => {
  assert.ok(existsSync(cli), `${cli} is missing: run yarn build first`)
  workspace = mkdtempSync(join(tmpdir(), 'elm-graphql-cli-'))
})

after(() => rmSync(workspace, { recursive: true, force: true }))

describe('information', { concurrency: true }, () => {
  test('--help lists every option and exits with 0', async () => {
    const result = await run(['--help'], folder())
    assertSuccess(result)
    // The URL argument, written <url> or [url] depending on the parser.
    assert.match(result.stdout, /[<[]url[>\]]/, show(result))
    for (const option of [
      '--introspection-file',
      '--schema-file',
      '--base',
      '--output',
      '--exclude-deprecated',
      '--header',
      '--scalar-codecs',
      '--skip-elm-format',
      '--skip-validation',
      '--one-of-as-records',
    ]) {
      assert.ok(result.stdout.includes(option), `--help does not mention ${option}\n${show(result)}`)
    }
  })

  test('--version prints the npm and the Elm package versions', async () => {
    const npmVersion = (
      JSON.parse(readFileSync(resolve(root, 'workspaces/cli/package.json'), 'utf8')) as { version: string }
    ).version
    const elmVersion = (
      JSON.parse(readFileSync(resolve(root, 'workspaces/elm-library/elm.json'), 'utf8')) as { version: string }
    ).version
    const result = await run(['--version'], folder())
    assertSuccess(result)
    assert.ok(result.stdout.includes(npmVersion), show(result))
    assert.ok(result.stdout.includes(elmVersion), show(result))
  })
})

describe('sources of the schema', { concurrency: true }, () => {
  test('--introspection-file generates into ./src/Api by default', async () => {
    const cwd = folder()
    assertSuccess(await run(['--introspection-file', starWarsIntrospection], cwd))
    const query = readFileSync(join(cwd, 'src/Api/Query.elm'), 'utf8')
    assert.match(query, /^module Api\.Query exposing/m)
    assert.match(query, /^-- Do not manually edit this file, it was auto-generated/m)
  })

  test('--schema-file reads a schema in SDL', async () => {
    const cwd = folder()
    assertSuccess(await run(['--schema-file', sdlSchema, '--output', 'gen'], cwd))
    assert.ok(existsSync(join(cwd, 'gen/Api/Query.elm')))
  })

  describe('a URL', () => {
    type Received = { headers: IncomingHttpHeaders; body: { query: string; variables: { includeDeprecated: boolean } } }
    // The requests by path: each test sends its requests to a path of its own,
    // since the tests run at the same time.
    const received = new Map<string, Received[]>()
    const introspection = readFileSync(starWarsIntrospection, 'utf8')
    const server = createServer((request, response) => {
      let body = ''
      request.on('data', (chunk: Buffer) => (body += chunk.toString()))
      request.on('end', () => {
        const path = request.url ?? ''
        received.set(path, [
          ...(received.get(path) ?? []),
          { headers: request.headers, body: JSON.parse(body) as Received['body'] },
        ])
        const { query } = JSON.parse(body) as Received['body']
        if (path.startsWith('/old-server') && query.includes('isOneOf')) {
          // A server that does not know @oneOf, as graphql-js answers.
          response
            .writeHead(400, { 'content-type': 'application/json' })
            .end(JSON.stringify({ errors: [{ message: 'Cannot query field "isOneOf" on type "__Type".' }] }))
        } else if (path === '/plain-text-old-server' && query.includes('isOneOf')) {
          // The same server behind a proxy that answers errors with plain text.
          response
            .writeHead(400, { 'content-type': 'text/plain' })
            .end('Cannot query field "isOneOf" on type "__Type".')
        } else if (path === '/null') {
          response.writeHead(200, { 'content-type': 'application/json' }).end('null')
        } else if (path === '/no-introspection') {
          response
            .writeHead(200, { 'content-type': 'application/json' })
            .end(JSON.stringify({ errors: [{ message: 'Introspection is disabled.' }] }))
        } else {
          response.writeHead(200, { 'content-type': 'application/json' }).end(introspection)
        }
      })
    })
    let url: string

    before(async () => {
      await new Promise<void>((listening) => server.listen(0, '127.0.0.1', listening))
      url = `http://127.0.0.1:${(server.address() as AddressInfo).port}`
    })

    after(() => server.close())

    test('sends the introspection query with the headers, and generates', async () => {
      const cwd = folder()
      const result = await run(
        [
          `${url}/headers`,
          '--output',
          'gen',
          '--header',
          'authorization: Bearer abc',
          '--header',
          'x-origin: http://a:8080',
        ],
        cwd
      )
      assertSuccess(result)
      const requests = received.get('/headers') ?? []
      assert.equal(requests.length, 1)
      const [request] = requests
      assert.equal(request!.headers.authorization, 'Bearer abc')
      // The value of a header is everything after its first colon.
      assert.equal(request!.headers['x-origin'], 'http://a:8080')
      assert.match(request!.body.query, /__schema/)
      // The query asks which input objects have @oneOf.
      assert.match(request!.body.query, /isOneOf/)
      assert.equal(request!.body.variables.includeDeprecated, true)
      assert.ok(existsSync(join(cwd, 'gen/Api/Query.elm')))
    })

    test('--one-of-as-records does not ask the server for @oneOf', async () => {
      assertSuccess(await run([`${url}/as-records`, '--output', 'gen', '--one-of-as-records'], folder()))
      assert.doesNotMatch(received.get('/as-records')?.[0]?.body.query ?? '', /isOneOf/)
    })

    test('a server that does not know @oneOf makes the command fail, and suggests --one-of-as-records', async () => {
      assertFailure(
        await run([`${url}/old-server`, '--output', 'gen'], folder()),
        /Cannot query field \\"isOneOf\\"/,
        /run the command again with --one-of-as-records, or update the GraphQL server so that it knows @oneOf/
      )
      assert.equal(received.get('/old-server')?.length, 1)
    })

    test('an answer in plain text that names isOneOf also makes the command fail with the hint', async () => {
      assertFailure(
        await run([`${url}/plain-text-old-server`, '--output', 'gen'], folder()),
        /not with a JSON object/,
        /run the command again with --one-of-as-records, or update the GraphQL server so that it knows @oneOf/
      )
      assert.equal(received.get('/plain-text-old-server')?.length, 1)
    })

    test('--one-of-as-records works with a server that does not know @oneOf', async () => {
      const cwd = folder()
      assertSuccess(await run([`${url}/old-server-as-records`, '--output', 'gen', '--one-of-as-records'], cwd))
      assert.equal(received.get('/old-server-as-records')?.length, 1)
      assert.ok(existsSync(join(cwd, 'gen/Api/Query.elm')))
    })

    test('another error of the introspection query suggests --one-of-as-records', async () => {
      assertFailure(
        await run([`${url}/no-introspection`, '--output', 'gen'], folder()),
        /Introspection is disabled/,
        /--one-of-as-records/
      )
      assert.equal(received.get('/no-introspection')?.length, 1)
    })

    test('an answer that is JSON but not an object fails with a message', async () => {
      const result = await run([`${url}/null`, '--output', 'gen'], folder())
      assertFailure(result, /answered with status 200, and not with a JSON object/)
      assert.doesNotMatch(result.stderr, /TypeError/, show(result))
    })

    test('--exclude-deprecated asks for the schema without deprecated fields', async () => {
      assertSuccess(await run([`${url}/deprecated`, '--output', 'gen', '--exclude-deprecated'], folder()))
      assert.equal(received.get('/deprecated')?.[0]?.body.variables.includeDeprecated, false)
    })
  })

  test('an unreachable URL fails', async () => {
    // Port 1 is reserved, and nothing listens there.
    assertFailure(await run(['http://127.0.0.1:1/graphql', '--output', 'gen'], folder()), /127\.0\.0\.1:1/)
  })

  test('a missing introspection file fails', async () => {
    assertFailure(await run(['--introspection-file', 'missing.json', '--output', 'gen'], folder()), /missing\.json/)
  })

  test('a missing schema file fails', async () => {
    assertFailure(await run(['--schema-file', 'missing.graphql', '--output', 'gen'], folder()))
  })
})

describe('options', { concurrency: true }, () => {
  test('--base and --output choose the modules and the folder', async () => {
    const cwd = folder()
    assertSuccess(
      await run(['--introspection-file', starWarsIntrospection, '--base', 'My.Api', '--output', 'gen'], cwd)
    )
    assert.match(readFileSync(join(cwd, 'gen/My/Api/Query.elm'), 'utf8'), /^module My\.Api\.Query exposing/m)
    assert.ok(!existsSync(join(cwd, 'src')))
  })

  test('the input objects with @oneOf are custom types', async () => {
    const cwd = folder()
    assertSuccess(await run(['--schema-file', oneOfSchema, '--output', 'gen'], cwd))
    const inputObject = readFileSync(join(cwd, 'gen/Api/InputObject.elm'), 'utf8')
    assert.match(inputObject, /^type ShapeFilter\n {4}= ShapeFilter_Id /m)
    assert.doesNotMatch(inputObject, /buildShapeFilter/)
  })

  test('two @oneOf fields with the same constructor fail, except with --one-of-as-records', async () => {
    const cwd = folder()
    writeFileSync(
      join(cwd, 'schema.graphql'),
      `type Query { search(input: SearchInput): String }
       input SearchInput @oneOf { By_Id: ID }
       input SearchInput_By @oneOf { id: ID }`
    )
    const args = ['--schema-file', 'schema.graphql', '--output', 'gen']
    assertFailure(await run(args, cwd), /SearchInput_By_Id: By_Id of SearchInput, and id of SearchInput_By/)
    assertSuccess(await run([...args, '--one-of-as-records'], cwd))
  })

  test('with --one-of-as-records, the input objects with @oneOf are records, as before', async () => {
    const cwd = folder()
    assertSuccess(await run(['--schema-file', oneOfSchema, '--output', 'gen', '--one-of-as-records'], cwd))
    const inputObject = readFileSync(join(cwd, 'gen/Api/InputObject.elm'), 'utf8')
    assert.match(inputObject, /^type alias ShapeFilter =\n {4}\{ /m)
    assert.match(inputObject, /^buildShapeFilter :/m)
  })

  test('--skip-elm-format writes the code without formatting it', async () => {
    const formatted = folder()
    const unformatted = folder()
    // With an empty PATH there is no elm-format to run.
    const emptyPath = folder()
    assertSuccess(await run(['--introspection-file', starWarsIntrospection], formatted))
    assertSuccess(
      await run(['--introspection-file', starWarsIntrospection, '--skip-elm-format'], unformatted, emptyPath)
    )
    assert.deepEqual(elmFiles(join(unformatted, 'src')), elmFiles(join(formatted, 'src')))
    assert.notEqual(
      readFileSync(join(unformatted, 'src/Api/Query.elm'), 'utf8'),
      readFileSync(join(formatted, 'src/Api/Query.elm'), 'utf8')
    )
  })

  test('without elm-format, the command fails and points to --skip-elm-format', async () => {
    const emptyPath = folder()
    assertFailure(await run(['--introspection-file', starWarsIntrospection], folder(), emptyPath), /--skip-elm-format/)
  })

  test('--scalar-codecs makes the generated code use that module', async () => {
    const cwd = folder()
    // An Elm project where the module exists: a copy of the generated Api.ScalarCodecs.
    writeFileSync(
      join(cwd, 'elm.json'),
      JSON.stringify({
        ...(JSON.parse(readFileSync(resolve(root, 'workspaces/end-to-end/elm.json'), 'utf8')) as object),
        'source-directories': ['src', resolve(root, 'workspaces/elm-library/src')],
      })
    )
    assertSuccess(await run(['--introspection-file', starWarsIntrospection], cwd))
    const template = readFileSync(join(cwd, 'src/Api/ScalarCodecs.elm'), 'utf8')
    writeFileSync(join(cwd, 'src/MyCodecs.elm'), template.replace(/^module Api\.ScalarCodecs /m, 'module MyCodecs '))

    const result = await run(['--introspection-file', starWarsIntrospection, '--scalar-codecs', 'MyCodecs'], cwd)
    assertSuccess(result)
    const usesMyCodecs = elmFiles(join(cwd, 'src/Api')).some((file) =>
      readFileSync(join(cwd, 'src/Api', file), 'utf8').includes('import MyCodecs')
    )
    assert.ok(usesMyCodecs, 'no generated module imports MyCodecs')
  })

  test('--scalar-codecs fails when the module does not compile', async () => {
    // No elm.json and no MyCodecs module: the check after the generation fails.
    assertFailure(
      await run(['--introspection-file', starWarsIntrospection, '--scalar-codecs', 'MyCodecs'], folder()),
      /MyCodecs/
    )
  })

  test('--skip-validation skips the check of the --scalar-codecs module', async () => {
    // As in the test above, the module does not compile, but nothing checks it.
    assertSuccess(
      await run(
        ['--introspection-file', starWarsIntrospection, '--scalar-codecs', 'MyCodecs', '--skip-validation'],
        folder()
      )
    )
  })
})

describe('the output folder', { concurrency: true }, () => {
  test('files of an earlier generation that are no longer generated go away', async () => {
    const cwd = folder()
    assertSuccess(await run(['--introspection-file', starWarsIntrospection], cwd))
    const stale = join(cwd, 'src/Api/Object/Stale.elm')
    writeFileSync(stale, readFileSync(join(cwd, 'src/Api/Query.elm')))
    assertSuccess(await run(['--introspection-file', starWarsIntrospection], cwd))
    assert.ok(!existsSync(stale), 'Stale.elm is still there')
  })

  test('a file that the original dillonkearns/elm-graphql generated is replaced', async () => {
    const cwd = folder()
    mkdirSync(join(cwd, 'src/Api'), { recursive: true })
    const old = join(cwd, 'src/Api/Old.elm')
    writeFileSync(
      old,
      '-- Do not manually edit this file, it was auto-generated by dillonkearns/elm-graphql\n' +
        '-- https://github.com/dillonkearns/elm-graphql\n\n' +
        'module Api.Old exposing (x)\n\nx = 1\n'
    )
    assertSuccess(await run(['--introspection-file', starWarsIntrospection], cwd))
    assert.ok(!existsSync(old), 'Old.elm is still there')
    assert.ok(existsSync(join(cwd, 'src/Api/Query.elm')))
  })

  test('a file the command did not generate stops it, and stays', async () => {
    const cwd = folder()
    mkdirSync(join(cwd, 'src/Api'), { recursive: true })
    const mine = join(cwd, 'src/Api/Mine.elm')
    writeFileSync(mine, 'module Api.Mine exposing (x)\n\nx = 1\n')
    assertFailure(await run(['--introspection-file', starWarsIntrospection], cwd), /Mine\.elm/)
    assert.equal(readFileSync(mine, 'utf8'), 'module Api.Mine exposing (x)\n\nx = 1\n')
    assert.ok(!existsSync(join(cwd, 'src/Api/Query.elm')))
  })
})

describe('invalid arguments', { concurrency: true }, () => {
  /** Runs with arguments the command must refuse, and checks that it wrote nothing. */
  async function refused(args: string[], ...patterns: RegExp[]): Promise<void> {
    const cwd = folder()
    assertFailure(await run(args, cwd), ...patterns)
    assert.deepEqual(readdirSync(cwd), [], 'the command wrote files')
  }

  test('no source of the schema', () => refused([]))

  test('two sources of the schema', () =>
    refused(['--introspection-file', starWarsIntrospection, '--schema-file', sdlSchema]))

  test('a URL and a file', () => refused(['http://127.0.0.1:1/graphql', '--schema-file', sdlSchema]))

  test('--base that is not an Elm module name', () =>
    refused(['--introspection-file', starWarsIntrospection, '--base', 'my.api'], /--base/, /my\.api/))

  test('--scalar-codecs that is not an Elm module name', () =>
    refused(
      ['--introspection-file', starWarsIntrospection, '--scalar-codecs', 'bad-name'],
      /--scalar-codecs/,
      /bad-name/
    ))

  test('--header without a colon', () => refused(['http://127.0.0.1:1/graphql', '--header', 'no-colon'], /no-colon/))

  test('--header with a file source, which has no request to send it with', () =>
    refused(['--introspection-file', starWarsIntrospection, '--header', 'a: b']))

  test('--exclude-deprecated with a file source', () =>
    refused(['--introspection-file', starWarsIntrospection, '--exclude-deprecated']))

  test('an unknown option', () =>
    refused(['--introspection-file', starWarsIntrospection, '--unknown-option'], /--unknown-option/))

  test('--base without a value', () => refused(['--introspection-file', starWarsIntrospection, '--base']))
})
