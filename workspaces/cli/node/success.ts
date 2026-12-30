// The message of a generation that worked. CliSuccess of cli-lib has no
// section for details, so this module prints one under it, in the layout of
// the sections of cli-lib: the label in bold, the lines indented below it.

import { CliSuccess } from '@elm-toolkit/cli-lib'
import { relative } from 'node:path'
import type { Generated } from './result-api.ts'

/**
 * Prints a generation that worked on stdout: the line of `CliSuccess.print`,
 * and under "Details:" the number of modules written and their folder.
 *
 * @param generated - what the generation wrote
 */
export function printGenerated(generated: Generated): void {
  const folder = relative(process.cwd(), generated.folder) || '.'
  const count = generated.files.filter((file) => file.endsWith('.elm')).length
  CliSuccess.print('elm-graphql', CliSuccess.create({ summary: 'The generation succeeded.' }))
  const lines = [`Modules written: ${count}`, `Folder: ${folder}`]
  console.info(`\n    \x1b[1mDetails:\x1b[0m\n${lines.map((line) => `        ${line}\x1b[0m`).join('\n')}\n`)
}
