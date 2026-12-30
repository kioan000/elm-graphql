// Tests of the quoting of the arguments of elm-format for the command line of
// Windows, which the tests of the command reach only on Windows.

import assert from 'node:assert/strict'
import { test } from 'node:test'
import { quoteWindowsArgument } from '../node/elm-format.ts'

test('a plain argument only gets quotes', () => {
  assert.equal(quoteWindowsArgument('C:\\Program Files\\elm'), '"C:\\Program Files\\elm"')
})

test('the backslashes at the end are doubled, so they do not escape the closing quote', () => {
  assert.equal(quoteWindowsArgument('gen\\Api\\'), '"gen\\Api\\\\"')
})

test('a quote gets a backslash, and the backslashes before it are doubled', () => {
  assert.equal(quoteWindowsArgument('x"y'), '"x\\"y"')
  assert.equal(quoteWindowsArgument('x\\"y'), '"x\\\\\\"y"')
})

test('a long run of backslashes is quick', () => {
  const start = performance.now()
  quoteWindowsArgument(`${'\\'.repeat(100_000)}"`)
  assert.ok(performance.now() - start < 1000)
})
