// Checks the generator against the generated code in the repository.
//
// It builds the generator, generates the code of every example and end-to-end
// schema again, and compiles all of it. Then it makes two checks, because the
// generated code is part of the public API:
//
// 1. The API of the generated code, read by workspaces/elm-api, must be the same
//    as in its snapshot, workspaces/end-to-end/api/<set>.txt. The snapshot does
//    not depend on the formatting or the imports of the code, so a new way of
//    writing the code keeps it. A change to the API must be deliberate: update
//    the snapshots with `yarn api:update` and commit them with the change.
// 2. The generated code must be the same as in Git: commit the code that the
//    generator writes.
//
// Before that, it checks that the elm-codegen helpers of the Elm package, in
// workspaces/cli/codegen/Gen, were written from its current API.
//
// Nothing is installed globally. The generator runs from this checkout, with the
// Elm tools of package.json (see tools.ts).

import { execFileSync } from 'node:child_process'
import { existsSync, readdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { elmApi } from '../workspaces/elm-api/api.ts'
import { elmBinary, libraryHelpersHash, root, run, sha256, withLibraryDocumentation } from './tools.ts'

const generator = resolve(root, 'workspaces/cli/dist/cli.js')

/** With --update-api, the script writes the API snapshots instead of comparing them. */
const updateApi = process.argv.includes('--update-api')

/** The generated modules of each API snapshot. */
const apiSets: Record<string, string> = {
  Github: 'workspaces/examples/src/Github',
  Swapi: 'workspaces/examples/src/Swapi',
  Normalize: 'workspaces/end-to-end/src/Normalize',
  EdgeCases: 'workspaces/end-to-end/src/EdgeCases',
  GithubNoFormat: 'workspaces/end-to-end/no-format-example/GithubNoFormat',
}

/** The folders that the generator writes, compared with Git at the end. */
const generatedFolders = [
  'workspaces/examples/src/Github',
  'workspaces/examples/src/Swapi',
  'workspaces/end-to-end/src/Normalize',
  'workspaces/end-to-end/src/EdgeCases',
  'workspaces/end-to-end/no-format-example',
]

function elmGraphql(cwd: string, args: string[]): void {
  run(process.execPath, [generator, ...args], cwd)
}

/** Compiles every Elm file in the given folders of `cwd`. */
function compileAll(cwd: string, folders: string[]): void {
  const files = folders.flatMap((folder) =>
    readdirSync(resolve(root, cwd, folder), { recursive: true, encoding: 'utf8' })
      .filter((file) => file.endsWith('.elm'))
      .map((file) => join(folder, file))
  )
  run(elmBinary, ['make', '--output', '/dev/null', ...files], cwd)
}

console.log('Building the generator...')
run(process.execPath, ['workspaces/cli/build.ts'])
elmGraphql('.', ['--version'])

console.log('Generating the examples...')
elmGraphql('workspaces/examples', ['--introspection-file', 'github-schema.json', '--base', 'Github', '--output', 'src'])
elmGraphql('workspaces/examples', [
  '--schema-file',
  'starwars-schema.json',
  '--base',
  'Swapi',
  '--scalar-codecs',
  'CustomScalarCodecs',
  '--output',
  'src',
])
compileAll('workspaces/examples', ['src'])

console.log('Generating the end-to-end tests...')
elmGraphql('workspaces/end-to-end', [
  '--schema-file',
  'end-to-end-schema.json',
  '--base',
  'Normalize',
  '--output',
  'src',
])
elmGraphql('workspaces/end-to-end', [
  '--introspection-file',
  '../examples/github-schema.json',
  '--base',
  'GithubNoFormat',
  '--output',
  'no-format-example',
  '--skip-elm-format',
])
elmGraphql('workspaces/end-to-end', ['--schema-file', 'edge-cases.gql', '--base', 'EdgeCases', '--output', 'src'])
compileAll('workspaces/end-to-end', ['no-format-example', 'src'])

console.log('Compiling the programs that use the generated code...')
run(elmBinary, ['make', 'src/NormalizeDemo.elm', '--output', '/dev/null'], 'workspaces/end-to-end')
run(
  elmBinary,
  ['make', 'src/Github.elm', 'src/Starwars.elm', 'src/SimpleMutation.elm', '--output', '/dev/null'],
  'workspaces/examples'
)
run(elmBinary, ['make', 'Main.elm', '--output', '/dev/null'], 'workspaces/examples/complex')

console.log('Checking the documentation of the Elm package and the helpers made from it...')
const libraryHash = withLibraryDocumentation(sha256)
if (!existsSync(libraryHelpersHash) || readFileSync(libraryHelpersHash, 'utf8').trim() !== libraryHash) {
  console.error('FAILURE: the elm-codegen helpers of the Elm package are out of date: its API changed.')
  console.error('Run `yarn workspace @dillonkearns/elm-graphql codegen:install` and commit workspaces/cli/codegen.')
  process.exit(1)
}

console.log(
  updateApi ? 'Writing the API snapshots...' : 'Comparing the API of the generated code with its snapshots...'
)
let apiChanged = false
for (const [name, folder] of Object.entries(apiSets)) {
  const snapshot = resolve(root, `workspaces/end-to-end/api/${name}.txt`)
  const lines = await elmApi(resolve(root, folder))
  if (updateApi) {
    writeFileSync(snapshot, lines.join('\n') + '\n')
    continue
  }
  const expected = readFileSync(snapshot, 'utf8')
    .split('\n')
    .filter((line) => line !== '')
  const removed = expected.filter((line) => !lines.includes(line))
  const added = lines.filter((line) => !expected.includes(line))
  if (removed.length > 0 || added.length > 0) {
    apiChanged = true
    console.error(`The API of ${folder} differs from workspaces/end-to-end/api/${name}.txt:`)
    for (const line of [...removed.map((line) => `- ${line}`), ...added.map((line) => `+ ${line}`)].slice(0, 40)) {
      console.error(`  ${line}`)
    }
    if (removed.length + added.length > 40) {
      console.error(`  ... ${removed.length + added.length - 40} more`)
    }
  }
}
if (apiChanged) {
  console.error('FAILURE: the API of the generated code changed.')
  console.error('If the change is deliberate, run `yarn api:update` and commit the snapshots with it.')
  process.exit(1)
}

console.log('Comparing the generated code with the code in Git...')
const changes = execFileSync('git', ['status', '--porcelain', '--', ...generatedFolders], {
  cwd: root,
  encoding: 'utf8',
})
if (changes.trim() !== '') {
  console.error('FAILURE: the generated code differs from the code in Git. Its API is the same.')
  console.error(changes)
  console.error('Commit the code that the generator writes.')
  console.error(`Look at the difference with: git diff -- ${generatedFolders.join(' ')}`)
  process.exit(1)
}

console.log('SUCCESS')
