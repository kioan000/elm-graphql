// Regenerates the elm-codegen helpers (codegen/Gen) of what the generated code
// calls: the package elm/json, and our Elm package, workspaces/elm-library,
// from the documentation of its current API. They are committed: run this to
// change the version of elm-codegen or of elm/json, and whenever the API of
// our Elm package changes. check-generated fails until then.
//
// elm-codegen runs through `yarn dlx`, so it is not a dependency: its command
// line tool depends on old packages that are deprecated and have advisories.
// elm-codegen skips what elm.codegen.json lists, so the list starts empty, and
// it ends without the documentation of our package, which is a temporary file.
import { execFileSync } from 'node:child_process'
import { rmSync, writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { libraryHelpersHash, sha256, toolsEnv, withLibraryDocumentation } from '../../../scripts/tools.ts'

const elmCodegen = 'elm-codegen@0.6.3'
const packages = { 'elm/json': '1.1.4' }

const cli = resolve(import.meta.dirname, '..')
const config = resolve(cli, 'codegen/elm.codegen.json')

function writeConfig(installed: Record<string, string>): void {
  const content = {
    'elm-codegen-version': elmCodegen.split('@')[1],
    'codegen-helpers': { packages: installed, local: [] },
  }
  writeFileSync(config, JSON.stringify(content, null, 4) + '\n')
}

function install(what: string): void {
  // yarn is a script on Windows, which needs a shell to start.
  execFileSync('yarn', ['dlx', elmCodegen, 'install', what], {
    cwd: cli,
    env: toolsEnv,
    stdio: 'inherit',
    shell: process.platform === 'win32',
  })
}

rmSync(resolve(cli, 'codegen/Gen'), { recursive: true, force: true })
writeConfig({})
for (const name of Object.keys(packages)) {
  install(name)
}
const hash = withLibraryDocumentation((docs) => {
  install(docs)
  return sha256(docs)
})
writeConfig(packages)
writeFileSync(libraryHelpersHash, hash + '\n')
console.log(`Regenerated the helpers in ${resolve(cli, 'codegen/Gen')}.`)
