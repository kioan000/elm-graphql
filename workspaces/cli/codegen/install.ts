// Regenerates the elm-codegen helpers of the packages that the generator
// writes code for (codegen/Gen). They are committed: run this only to change
// the version of elm-codegen or of a package.
//
// elm-codegen runs through `yarn dlx`, so it is not a dependency: its command
// line tool depends on old packages that are deprecated and have advisories.
// elm-codegen skips a package that elm.codegen.json lists, so the list starts
// empty.
import { execSync } from 'node:child_process'
import { rmSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const elmCodegen = 'elm-codegen@0.6.3'
const packages = ['elm/json']

const folder = fileURLToPath(new URL('.', import.meta.url))
rmSync(new URL('Gen', import.meta.url), { recursive: true, force: true })
writeFileSync(
  new URL('elm.codegen.json', import.meta.url),
  JSON.stringify(
    {
      'elm-codegen-version': elmCodegen.split('@')[1],
      'codegen-helpers': { packages: {}, local: [] },
    },
    null,
    4
  ) + '\n'
)
for (const name of packages) {
  execSync(`yarn dlx ${elmCodegen} install ${name}`, {
    cwd: new URL('..', import.meta.url),
    stdio: 'inherit',
  })
}
console.log(`Regenerated the helpers in ${folder}Gen.`)
