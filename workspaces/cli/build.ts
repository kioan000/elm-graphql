// Builds the elm-graphql command into dist/.
//
// 1. Writes node/versions.ts from the package.json of this workspace and from the
//    elm.json of the Elm library: the command reports the versions of the npm
//    package and of the Elm package it targets.
// 2. Compiles the Elm generator, src/Main.elm, with --optimize into
//    dist/elm.cjs, so the command does not compile anything when it runs.
// 3. Compiles the TypeScript of node/ into dist/, with tsconfig.build.json.
//    dist/cli.js is the command.
//
// With --versions-only, the script does step 1 and stops. The type check needs
// that file but not the build.

import { chmodSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { CliError } from '@elm-toolkit/cli-lib'
import { Command } from 'commander'
import { CompileError, compileToString } from '@elm-toolkit/node-elm-compiler/result-api'
import { elmBinary, run, tscScript } from '../../scripts/tools.ts'

/** The folder of this workspace. */
const here = import.meta.dirname

function readVersion(file: string): string {
  const content: unknown = JSON.parse(readFileSync(resolve(here, file), 'utf8'))
  if (typeof content === 'object' && content !== null && 'version' in content && typeof content.version === 'string') {
    return content.version
  }
  throw new Error(`${file} has no "version" field.`)
}

const options = new Command('build.ts')
  .description('Builds the command into dist/.')
  .option('--versions-only', 'write node/versions.ts and stop')
  .helpOption('--help', 'print this help')
  .parse()
  .opts<{ versionsOnly?: true }>()

const npmVersion = readVersion('package.json')
const elmVersion = readVersion('../elm-library/elm.json')

const template = readFileSync(resolve(here, 'node/versions.ts.template'), 'utf8')
writeFileSync(
  resolve(here, 'node/versions.ts'),
  template.replace('%%NPM_VERSION%%', npmVersion).replace('%%ELM_VERSION%%', elmVersion)
)
console.log(`Wrote node/versions.ts with npm ${npmVersion} and elm ${elmVersion}.`)

if (options.versionsOnly !== true) {
  const dist = resolve(here, 'dist')
  rmSync(dist, { recursive: true, force: true })
  mkdirSync(dist)

  const compiled = await compileToString('src/Main.elm', {
    cwd: here,
    optimize: true,
    pathToElm: elmBinary,
  })
  if (compiled.type_ === 'Err') {
    CliError.print(CompileError.title(compiled.error), CompileError.toCliError(compiled.error))
    process.exit(1)
  }
  writeFileSync(resolve(dist, 'elm.cjs'), compiled.value.javascript)
  console.log('Compiled the Elm generator into dist/elm.cjs.')

  run(process.execPath, [tscScript, '-p', 'tsconfig.build.json'], here)
  chmodSync(resolve(dist, 'cli.js'), 0o755)
  console.log('Built dist/cli.js.')
}
