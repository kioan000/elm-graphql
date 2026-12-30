// Prepares a release of the command: `yarn release 1.0.0-alpha.2`.
//
// 1. Sets the version in workspaces/cli/package.json.
// 2. Turns the Unreleased section of CHANGELOG.md into the section of that
//    version, dated today, and updates the comparison links at the bottom.
// 3. Points the URLs of the archive in the READMEs and in docs/ at the release
//    of that version.
// 4. Builds the command and packs it into archives/, as
//    kioan000-elm-graphql-<version>.tgz, the archive that the release workflow
//    attaches to the release of the tag v<version>.
//
// It commits nothing, so you can read the changes first. It stops before
// changing anything when the working tree has changes, when the
// version is not a semver version, or when the Unreleased section is empty.

import { execFileSync } from 'node:child_process'
import { mkdirSync, readdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { Command, InvalidArgumentError } from 'commander'
import { root, run } from './tools.ts'

const repository = 'https://github.com/kioan000/elm-graphql'
const packageFile = resolve(root, 'workspaces/cli/package.json')
const changelogFile = resolve(root, 'CHANGELOG.md')
const archives = resolve(root, 'archives')
/** The pages that hold the URL of the archive: the READMEs and the documentation. */
const pages = [
  'README.md',
  'workspaces/cli/README.md',
  'workspaces/elm-library/README.md',
  ...readdirSync(resolve(root, 'docs'), { recursive: true, encoding: 'utf8' })
    .filter((file) => file.endsWith('.md'))
    .map((file) => join('docs', file)),
].map((file) => resolve(root, file))
const archiveUrl = /releases\/download\/v[0-9A-Za-z.-]+\/kioan000-elm-graphql-[0-9A-Za-z.-]+\.tgz/g

// The pattern from semver.org, without build metadata, which npm drops.
const semver =
  /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-((?:0|[1-9]\d*|\d*[a-zA-Z-][0-9a-zA-Z-]*)(?:\.(?:0|[1-9]\d*|\d*[a-zA-Z-][0-9a-zA-Z-]*))*))?$/

function fail(message: string): never {
  console.error(`FAILURE: ${message}`)
  process.exit(1)
}

/** The version on the command line, which must be a semver version. */
function semverVersion(value: string): string {
  if (!semver.test(value)) {
    throw new InvalidArgumentError('I expected a semver version, such as 1.0.0 or 1.0.0-alpha.2.')
  }
  return value
}

const version = new Command('yarn release')
  .description('Sets the version of the command, dates its section in the changelog, and packs it into archives/.')
  .argument('<version>', 'the version of the release, such as 1.0.0 or 1.0.0-alpha.2', semverVersion)
  .helpOption('--help', 'print this help')
  .showHelpAfterError('(yarn release --help shows how to run it)')
  .parse().processedArgs[0] as string

const changes = execFileSync('git', ['status', '--porcelain'], { cwd: root, encoding: 'utf8' })
if (changes.trim() !== '') {
  fail(`the working tree has changes. Commit or stash them first:\n${changes}`)
}

const manifest: { version: string } = JSON.parse(readFileSync(packageFile, 'utf8'))
if (manifest.version === version) {
  fail(`workspaces/cli/package.json is already at ${version}.`)
}

/**
 * The changelog with the Unreleased section turned into the section of
 * `version`. The link of Unreleased compares the last version with HEAD; before
 * the first version it lists the commits of HEAD.
 */
function release(changelog: string, today: string): string {
  const heading = '## [Unreleased]\n'
  const start = changelog.indexOf(heading)
  if (start < 0) {
    fail('CHANGELOG.md has no "## [Unreleased]" section.')
  }
  if (changelog.includes(`## [${version}]`)) {
    fail(`CHANGELOG.md already has a section for ${version}.`)
  }
  const afterHeading = start + heading.length
  const next = changelog.slice(afterHeading).search(/^## \[|^\[[^\]]+\]: /m)
  const end = next < 0 ? changelog.length : afterHeading + next
  if (changelog.slice(afterHeading, end).trim() === '') {
    fail('the Unreleased section of CHANGELOG.md is empty: there is nothing to release.')
  }

  const link = /^\[Unreleased\]: .*$/m
  const previous = changelog.match(/^\[Unreleased\]: .*\/compare\/v(.+)\.\.\.HEAD$/m)?.[1]
  const versionLink =
    previous === undefined
      ? `[${version}]: ${repository}/releases/tag/v${version}`
      : `[${version}]: ${repository}/compare/v${previous}...v${version}`
  if (!link.test(changelog)) {
    fail('CHANGELOG.md has no link for [Unreleased] at the bottom.')
  }

  return (
    changelog.slice(0, afterHeading) +
    `\n## [${version}] - ${today}\n` +
    changelog
      .slice(afterHeading)
      .replace(link, `[Unreleased]: ${repository}/compare/v${version}...HEAD\n${versionLink}`)
  )
}

const now = new Date()
const today = [now.getFullYear(), now.getMonth() + 1, now.getDate()]
  .map((part) => String(part).padStart(2, '0'))
  .join('-')
const changelog = release(readFileSync(changelogFile, 'utf8'), today)

manifest.version = version
writeFileSync(packageFile, `${JSON.stringify(manifest, null, 2)}\n`)
writeFileSync(changelogFile, changelog)
for (const page of pages) {
  const text = readFileSync(page, 'utf8')
  writeFileSync(page, text.replace(archiveUrl, `releases/download/v${version}/kioan000-elm-graphql-${version}.tgz`))
}
console.log(`Set the version to ${version} in workspaces/cli/package.json, CHANGELOG.md, the READMEs and docs/.`)

// Yarn names a scoped archive @kioan000-elm-graphql-<version>.tgz. The at sign
// is dropped, as npm pack does, so that the name works in a URL as it is.
mkdirSync(archives, { recursive: true })
run('yarn', ['workspace', '@kioan000/elm-graphql', 'pack', '--out', resolve(archives, '%s-%v.tgz')])
const archive = resolve(archives, `kioan000-elm-graphql-${version}.tgz`)
renameSync(resolve(archives, `@kioan000-elm-graphql-${version}.tgz`), archive)

console.log(`
Packed ${archive}.
Read the changes with git diff, then commit them. Once they are on master, tag
the commit with v${version} and push the tag: the release workflow publishes
the release with the archive.`)
