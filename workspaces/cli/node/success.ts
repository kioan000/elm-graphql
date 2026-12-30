// The message of a generation that worked. CliSuccess of cli-lib has no
// section for details, so this module prints one under it, in the layout of
// the sections of cli-lib: the label in bold, the lines indented below it.

import { CliSuccess } from '@elm-toolkit/cli-lib'
import { relative, sep } from 'node:path'
import type { Generated } from './result-api.ts'

const operations = ['Query', 'Mutation', 'Subscription']
const folders = ['Object', 'Interface', 'Union', 'Enum']

/**
 * The modules of a generation, by kind: the operations, the number of modules
 * in each folder, such as `Api.Object.*  3 modules`, and the other modules.
 *
 * @param generated - what the generation wrote
 * @param base - the module that the generated modules go under
 * @returns one line for each kind that has modules
 */
export function modulesByKind(generated: Generated, base: ReadonlyArray<string>): string[] {
  const modules = generated.files
    .filter((file) => file.endsWith('.elm'))
    .map((file) => relative(generated.folder, file).slice(0, -'.elm'.length).split(sep))
  const prefix = base.join('.')
  const topLevel = modules.filter((parts) => parts.length === 1).map(([name = '']) => name)
  const counts = folders
    .map((folder) => ({ folder, count: modules.filter((parts) => parts.length > 1 && parts[0] === folder).length }))
    .filter(({ count }) => count > 0)
  const width = Math.max(0, ...counts.map(({ folder }) => `${prefix}.${folder}.*`.length))
  const others = topLevel.filter((name) => !operations.includes(name)).sort()
  return [
    operations
      .filter((name) => topLevel.includes(name))
      .map((name) => `${prefix}.${name}`)
      .join(', '),
    ...counts.map(
      ({ folder, count }) => `${`${prefix}.${folder}.*`.padEnd(width)}  ${count} ${count === 1 ? 'module' : 'modules'}`
    ),
    others.map((name) => `${prefix}.${name}`).join(', '),
  ].filter((line) => line !== '')
}

/**
 * Prints a generation that worked on stdout: the line of `CliSuccess.print`,
 * with the number of modules and their folder, and the modules by kind under
 * "Details:".
 *
 * @param generated - what the generation wrote
 * @param base - the module that the generated modules go under
 */
export function printGenerated(generated: Generated, base: ReadonlyArray<string>): void {
  const folder = relative(process.cwd(), generated.folder) || '.'
  const count = generated.files.filter((file) => file.endsWith('.elm')).length
  CliSuccess.print('elm-graphql', CliSuccess.create({ summary: `Generated ${count} modules in ${folder}.` }))
  const lines = modulesByKind(generated, base)
  console.info(`\n    \x1b[1mDetails:\x1b[0m\n${lines.map((line) => `        ${line}\x1b[0m`).join('\n')}\n`)
}
