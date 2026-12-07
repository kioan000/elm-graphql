// Checks the generator against the generated code in the repository.
//
// It builds the generator, generates the code of every example and end-to-end
// schema again, and compiles all of it. Then it fails when the new code differs
// from the code in Git, because the generated code is part of the public API:
// a change to it must be deliberate and committed with the change that causes it.
//
// Nothing is installed globally. The generator runs from this checkout, with the
// Elm tools of package.json (see tools.ts).

import { execFileSync } from 'node:child_process'
import { readdirSync, rmSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { elmBinary, root, run } from './tools.ts'

const generator = resolve(root, 'dist/cli.js')

/** The folders that the generator writes, compared with Git at the end. */
const generatedFolders = [
  'examples/src/Github',
  'examples/src/Swapi',
  'ete_tests/src/Normalize',
  'ete_tests/src/EdgeCases',
  'ete_tests/no-format-example',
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
run(process.execPath, ['scripts/build.ts'])
elmGraphql('.', ['--version'])

console.log('Generating the examples...')
elmGraphql('examples', ['--introspection-file', 'github-schema.json', '--base', 'Github', '--output', 'src'])
elmGraphql('examples', [
  '--schema-file',
  '../schemas/starwars-schema.json',
  '--base',
  'Swapi',
  '--scalar-codecs',
  'CustomScalarCodecs',
  '--output',
  'src',
])
compileAll('examples', ['src'])

console.log('Generating the end-to-end tests...')
elmGraphql('ete_tests', [
  '--schema-file',
  '../schemas/end-to-end-schema.json',
  '--base',
  'Normalize',
  '--output',
  'src',
])
elmGraphql('ete_tests', [
  '--introspection-file',
  '../examples/github-schema.json',
  '--base',
  'GithubNoFormat',
  '--output',
  'no-format-example',
  '--skip-elm-format',
])
elmGraphql('ete_tests', ['--schema-file', 'edge-cases.gql', '--base', 'EdgeCases', '--output', 'src'])
compileAll('ete_tests', ['no-format-example', 'src'])

console.log('Compiling the programs that use the generated code...')
run(elmBinary, ['make', 'src/NormalizeDemo.elm', '--output', '/dev/null'], 'ete_tests')
run(
  elmBinary,
  ['make', 'src/Github.elm', 'src/Starwars.elm', 'src/SimpleMutation.elm', '--output', '/dev/null'],
  'examples'
)
run(elmBinary, ['make', 'Main.elm', '--output', '/dev/null'], 'examples/complex')

console.log('Checking the documentation of the Elm package...')
run(elmBinary, ['make', '--docs=documentation.json'])
rmSync(resolve(root, 'documentation.json'))

console.log('Comparing the generated code with the code in Git...')
const changes = execFileSync('git', ['status', '--porcelain', '--', ...generatedFolders], {
  cwd: root,
  encoding: 'utf8',
})
if (changes.trim() !== '') {
  console.error('FAILURE: the generated code differs from the code in Git.')
  console.error(changes)
  console.error(`Look at the difference with: git diff -- ${generatedFolders.join(' ')}`)
  process.exit(1)
}

console.log('SUCCESS')
