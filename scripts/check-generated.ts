// Checks the generator against the generated code in the repository.
//
// It builds the generator, generates the code of every example and end-to-end
// schema again, and compiles all of it. The generated code is part of the
// public API, so it must be the same as in Git: commit the code that the
// generator writes.
//
// Before that, it checks that the elm-codegen helpers of the Elm package, in
// workspaces/cli/codegen/Gen, were written from its current API, and that the
// copies of the licenses in workspaces/cli match the ones at the root.
//
// Nothing is installed globally. The generator runs from this checkout, with the
// Elm tools of package.json (see tools.ts).

import { execFileSync } from 'node:child_process'
import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { elmBinary, libraryHelpersHash, root, run, sha256, withLibraryDocumentation } from './tools.ts'

const generator = resolve(root, 'workspaces/cli/dist/cli.js')

/** The folders that the generator writes, compared with Git at the end. */
const generatedFolders = [
  'workspaces/examples/src/Github',
  'workspaces/examples/src/Swapi',
  'workspaces/end-to-end/src/Normalize',
  'workspaces/end-to-end/src/EdgeCases',
  'workspaces/end-to-end/src/OneOfDefault',
  'workspaces/end-to-end/src/OneOfAsRecords',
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
  'schemas/normalize.json',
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
elmGraphql('workspaces/end-to-end', [
  '--schema-file',
  'schemas/edge-cases.gql',
  '--base',
  'EdgeCases',
  '--output',
  'src',
])
elmGraphql('workspaces/end-to-end', [
  '--schema-file',
  'schemas/one-of.gql',
  '--base',
  'OneOfDefault',
  '--output',
  'src',
])
elmGraphql('workspaces/end-to-end', [
  '--schema-file',
  'schemas/one-of.gql',
  '--base',
  'OneOfAsRecords',
  '--output',
  'src',
  '--one-of-as-records',
])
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
  console.error('Run `yarn workspace @kioan000/elm-graphql codegen:install` and commit workspaces/cli/codegen.')
  process.exit(1)
}

// The package of the command carries copies of the licenses, since its archive
// holds only the files of workspaces/cli.
console.log('Checking the licenses in the package of the command...')
for (const file of ['LICENSE', 'THIRD_PARTY_NOTICES.md']) {
  if (readFileSync(resolve(root, file), 'utf8') !== readFileSync(resolve(root, 'workspaces/cli', file), 'utf8')) {
    console.error(`FAILURE: workspaces/cli/${file} differs from ${file} at the root.`)
    console.error(`Copy it again: cp ${file} workspaces/cli/${file}`)
    process.exit(1)
  }
}

console.log('Comparing the generated code with the code in Git...')
const changes = execFileSync('git', ['status', '--porcelain', '--', ...generatedFolders], {
  cwd: root,
  encoding: 'utf8',
})
if (changes.trim() !== '') {
  console.error('FAILURE: the generated code differs from the code in Git.')
  console.error(changes)
  console.error('Commit the code that the generator writes.')
  console.error(`Look at the difference with: git diff -- ${generatedFolders.join(' ')}`)
  process.exit(1)
}

console.log('SUCCESS')
