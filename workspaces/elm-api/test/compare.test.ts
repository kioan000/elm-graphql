// Tests of the comparison of Elm code on real generated code, which elm-test
// cannot read: the GitHub code with and without elm-format must be the same
// program, apart from the documentation, whose Markdown elm-format rewrites,
// and a change of one character must not be.

import assert from 'node:assert/strict'
import { resolve } from 'node:path'
import { test } from 'node:test'
import { elmDifferences, elmFiles } from '../api.ts'

const root = resolve(import.meta.dirname, '../../..')
const library = elmFiles(resolve(root, 'workspaces/elm-library/src'))
const github = elmFiles(resolve(root, 'workspaces/examples/src/Github'))
const githubNoFormat = elmFiles(resolve(root, 'workspaces/end-to-end/no-format-example/GithubNoFormat'), (source) =>
  source.replaceAll('GithubNoFormat', 'Github')
)

test('the GitHub code with and without elm-format is the same program, documentation aside', async () => {
  assert.deepEqual(await elmDifferences(github, githubNoFormat, { documentation: false, known: library }), [])
})

test('elm-format rewrites the Markdown of documentation, which the comparison sees', async () => {
  const differences = await elmDifferences(github, githubNoFormat, { known: library })
  assert.ok(differences.length > 0)
  for (const difference of differences) {
    assert.match(difference, /: the documentation differs\./)
  }
})

test('a change of one string in the GitHub code is a difference, in its module and declaration', async () => {
  const changed = github.map((file) =>
    file.path === 'Object/Repository.elm'
      ? { ...file, source: file.source.replace('"nameWithOwner"', '"nameWithOwnr"') }
      : file
  )
  const differences = await elmDifferences(github, changed, { known: library })
  assert.equal(differences.length, 1, differences.join('\n'))
  assert.match(differences[0] ?? '', /^Github\.Object\.Repository\.nameWithOwner: the code differs/)
})
