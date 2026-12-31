// Checks the code in the documentation, docs/**/*.md.
//
// - Every ```elm block compiles. A block that starts with `module` is compiled
//   as it is. Any other block is a list of declarations with their imports: the
//   script puts `module Docs.<Page>.Block<N> exposing (..)` above it.
//   ```elm continued adds the block to the module of the block before it, and
//   ```elm skip leaves the block out.
// - Blocks after a ```graphql schema block compile against the code that the
//   command generates from that schema, with the base Api. Options of the
//   command can follow, as in ```graphql schema --scalar-codecs=ScalarCodecs;
//   the script adds --skip-validation, since the codecs are compiled with the
//   blocks. The other blocks compile against the generated code of the
//   examples, Swapi and Github.
// - Every Elm block is formatted as elm-format writes it.
// - The options in the table of docs/reference/command.md are the options that
//   commander gives the command, no more and no less.
// - docs/README.md, the index, is the only page at the top of docs/: the other
//   pages are in tutorials/, how-to/, reference/ and explanation/, and each one
//   ends with a link back to the index.
//
// A problem is reported at its line in the Markdown file. The script builds the
// command first, as check-generated does, and writes its files to
// elm-stuff/check-docs.

import { execFileSync } from 'node:child_process'
import { mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join, relative, resolve } from 'node:path'
import { CliError } from '@elm-toolkit/cli-lib'
import { CompileError, dryCompile } from '@elm-toolkit/node-elm-compiler/result-api'
import { elmBinary, root, run, toolsEnv } from './tools.ts'

const docs = resolve(root, 'docs')
const work = resolve(root, 'elm-stuff/check-docs')
const command = resolve(root, 'workspaces/cli/dist/cli.js')
const library = resolve(root, 'workspaces/elm-library/src')
const examples = resolve(root, 'workspaces/examples')

/** A fenced block of a Markdown file. `line` is the line of its first line of code, counted from 1. */
type Block = { file: string; line: number; language: string; meta: string[]; code: string }

/** A part of a module: the code of one block, and the line of the module where it starts. */
type Piece = { block: Block; moduleLine: number }

/** An Elm module made from blocks, in a unit that compiles together. */
type Module = { name: string; text: string; pieces: Piece[] }

/** Modules that compile against the same generated code. */
type Unit = { name: string; schema: Block | null; modules: Module[] }

type Problem = { file: string; line: number; message: string }

const problems: Problem[] = []

function markdownFiles(folder: string): string[] {
  return readdirSync(folder, { recursive: true, encoding: 'utf8' })
    .filter((file) => file.endsWith('.md'))
    .map((file) => join(folder, file))
    .sort()
}

/** The fenced blocks of a Markdown file, without the indentation of their fence. */
function blocks(file: string): Block[] {
  const lines = readFileSync(file, 'utf8').split('\n')
  const found: Block[] = []
  let index = 0
  while (index < lines.length) {
    const opening = lines[index]?.match(/^(\s*)(`{3,}|~{3,})\s*(\S*)\s*(.*)$/)
    index += 1
    if (opening === null || opening === undefined) {
      continue
    }
    const [, indent = '', fence = '', language = '', meta = ''] = opening
    const start = index
    const code: string[] = []
    while (index < lines.length && !(lines[index] ?? '').trim().startsWith(fence)) {
      const line = lines[index] ?? ''
      code.push(line.startsWith(indent) ? line.slice(indent.length) : line.trimStart())
      index += 1
    }
    index += 1
    found.push({
      file,
      line: start + 1,
      language,
      meta: meta.split(/\s+/).filter((word) => word !== ''),
      code: code.join('\n'),
    })
  }
  return found
}

/** `docs/how-to/send-a-request.md` gives `Docs.HowTo.SendARequest`. */
function pageModule(file: string): string {
  const parts = relative(docs, file).replace(/\.md$/, '').split(/[\\/]/)
  const words = parts.map((part) =>
    part
      .split(/[^A-Za-z0-9]+/)
      .filter((word) => word !== '')
      .map((word) => word[0]!.toUpperCase() + word.slice(1))
      .join('')
  )
  return ['Docs', ...words].join('.')
}

/** Groups the Elm blocks of the documentation into units and modules. */
function units(files: string[]): Unit[] {
  const examplesUnit: Unit = { name: 'examples', schema: null, modules: [] }
  const all: Unit[] = [examplesUnit]
  for (const file of files) {
    let unit = examplesUnit
    let count = 0
    let previous: Module | null = null
    for (const block of blocks(file)) {
      if (block.language === 'graphql' && block.meta.includes('schema')) {
        unit = { name: `${relative(docs, file)}:${block.line}`, schema: block, modules: [] }
        all.push(unit)
        previous = null
      } else if (block.language === 'elm' && !block.meta.includes('skip')) {
        if (block.meta.includes('continued')) {
          if (previous === null) {
            problems.push({ file, line: block.line, message: '```elm continued needs an Elm block before it.' })
            continue
          }
          previous.pieces.push({ block, moduleLine: previous.text.split('\n').length + 3 })
          previous.text = `${previous.text}\n\n\n${block.code}`
        } else {
          count += 1
          const name = `${pageModule(file)}.Block${count}`
          const isModule = /^(port\s+)?module\s/.test(block.code)
          const header = isModule ? '' : `module ${name} exposing (..)\n\n`
          const moduleName = isModule ? (block.code.match(/^(?:port\s+)?module\s+(\S+)/)?.[1] ?? name) : name
          previous = {
            name: moduleName,
            text: header + block.code,
            pieces: [{ block, moduleLine: header === '' ? 1 : 3 }],
          }
          unit.modules.push(previous)
        }
      }
    }
  }
  return all.filter((unit) => unit.modules.length > 0 || unit.schema !== null)
}

/** The Markdown file and line of a line of a module. */
function source(module: Module, line: number): { file: string; line: number } {
  const piece = [...module.pieces].reverse().find((candidate) => candidate.moduleLine <= line) ?? module.pieces[0]!
  return { file: piece.block.file, line: piece.block.line + Math.max(0, line - piece.moduleLine) }
}

/** The text of a message of the JSON report of Elm, without its styles. */
function messageText(message: unknown): string {
  if (!Array.isArray(message)) {
    return String(message)
  }
  return message
    .map((part: unknown) =>
      typeof part === 'string'
        ? part
        : typeof part === 'object' && part !== null && 'string' in part
          ? String(part.string)
          : ''
    )
    .join('')
}

type ElmReport =
  | { type: 'error'; path: string | null; title: string; message: unknown }
  | {
      type: 'compile-errors'
      errors: { path: string; problems: { title: string; region: { start: { line: number } }; message: unknown }[] }[]
    }

/** Writes the modules of a unit, compiles them, and records the problems at their lines in the Markdown files. */
async function compileUnit(unit: Unit, folder: string, sourceDirectories: string[]): Promise<void> {
  const elmJson = JSON.parse(readFileSync(resolve(examples, 'elm.json'), 'utf8')) as { 'source-directories': string[] }
  elmJson['source-directories'] = [library, ...sourceDirectories, resolve(folder, 'snippets')]
  writeFileSync(resolve(folder, 'elm.json'), JSON.stringify(elmJson, null, 4))

  const byPath = new Map<string, Module>()
  for (const module of unit.modules) {
    const path = resolve(folder, 'snippets', `${module.name.replaceAll('.', '/')}.elm`)
    mkdirSync(dirname(path), { recursive: true })
    writeFileSync(path, `${module.text}\n`)
    byPath.set(path, module)
  }
  if (byPath.size === 0) {
    return
  }

  const result = await dryCompile([...byPath.keys()], { cwd: folder, pathToElm: elmBinary, report: 'json' })
  if (result.type_ === 'Ok') {
    return
  }
  if (result.error.type_ !== 'CompileFailed') {
    CliError.print(CompileError.title(result.error), CompileError.toCliError(result.error))
    process.exit(1)
  }
  const report = JSON.parse(result.error.output) as ElmReport
  if (report.type === 'error') {
    const module = report.path === null ? undefined : byPath.get(resolve(folder, report.path))
    const where = module === undefined ? { file: unit.modules[0]!.pieces[0]!.block.file, line: 1 } : source(module, 1)
    problems.push({ ...where, message: `${report.title}\n${messageText(report.message)}` })
    return
  }
  for (const error of report.errors) {
    const module = byPath.get(resolve(folder, error.path))
    for (const problem of error.problems) {
      const where =
        module === undefined
          ? { file: error.path, line: problem.region.start.line }
          : source(module, problem.region.start.line)
      problems.push({ ...where, message: `${problem.title}\n${messageText(problem.message)}` })
    }
  }
}

/** Generates the code of the schema of a unit with the command, into `folder`/generated. */
function generate(unit: Unit, folder: string): boolean {
  const schema = unit.schema!
  const schemaFile = resolve(folder, 'schema.graphql')
  writeFileSync(schemaFile, schema.code)
  try {
    const options = schema.meta.filter((word) => word.startsWith('--'))
    execFileSync(
      process.execPath,
      [command, '--schema-file', schemaFile, '--output', resolve(folder, 'generated'), '--skip-validation', ...options],
      {
        cwd: folder,
        env: toolsEnv,
        encoding: 'utf8',
        stdio: 'pipe',
      }
    )
    return true
  } catch (error) {
    const output =
      error instanceof Error && 'stdout' in error && 'stderr' in error
        ? `${String(error.stdout)}${String(error.stderr)}`
        : String(error)
    problems.push({
      file: schema.file,
      line: schema.line,
      message: `The command could not generate the code of this schema:\n${output}`,
    })
    return false
  }
}

/** Records the Elm blocks that elm-format would write differently. */
function checkFormat(unit: Unit): void {
  for (const module of unit.modules) {
    for (const piece of module.pieces) {
      const code = piece.block.code.trim()
      const isModule = /^(port\s+)?module\s/.test(code)
      const text = isModule ? code : `module Docs.Format exposing (..)\n\n${code}`
      let formatted: string
      try {
        formatted = execFileSync('elm-format', ['--stdin', '--elm-version=0.19'], {
          input: `${text}\n`,
          env: toolsEnv,
          encoding: 'utf8',
          stdio: ['pipe', 'pipe', 'pipe'],
        })
      } catch {
        // A block that does not parse is a compile error already.
        continue
      }
      const body = isModule ? formatted.trim() : formatted.split('\n').slice(1).join('\n').trim()
      if (body !== code) {
        const expected = body.split('\n')
        const actual = code.split('\n')
        const first = expected.findIndex((line, index) => line !== actual[index])
        const at = first < 0 ? Math.min(expected.length, actual.length) : first
        problems.push({
          file: piece.block.file,
          line: piece.block.line + at,
          message: [
            'elm-format writes this block differently, from this line on.',
            'Found:',
            ...actual.slice(at, at + 4).map((line) => `  | ${line}`),
            'elm-format writes:',
            ...expected.slice(at, at + 4).map((line) => `  | ${line}`),
          ].join('\n'),
        })
      }
    }
  }
}

/**
 * Compares the options in the table of docs/reference/command.md with those of
 * the command, as commander lists them in its help.
 */
async function checkOptions(): Promise<void> {
  const page = resolve(docs, 'reference/command.md')
  let text: string
  try {
    text = readFileSync(page, 'utf8')
  } catch {
    problems.push({ file: page, line: 1, message: 'The page that lists the options of the command is missing.' })
    return
  }
  const documented = new Map<string, number>()
  text.split('\n').forEach((line, index) => {
    const first = line.match(/^\|\s*`(--[a-z-]+)/)
    if (first?.[1] !== undefined) {
      documented.set(first[1], index + 1)
    }
  })
  // program.ts imports versions.ts, which the build writes, so it is loaded only now.
  const { program } = await import('../workspaces/cli/node/program.ts')
  const actual = new Set(
    program
      .createHelp()
      .visibleOptions(program)
      .flatMap((option) => (option.long === undefined ? [] : [option.long]))
  )
  for (const option of actual) {
    if (!documented.has(option)) {
      problems.push({
        file: page,
        line: 1,
        message: `The command has the option ${option}, which the table does not list.`,
      })
    }
  }
  for (const [option, line] of documented) {
    if (!actual.has(option)) {
      problems.push({ file: page, line, message: `The table lists ${option}, which the command does not have.` })
    }
  }
}

console.log('Building the command...')
run(process.execPath, ['workspaces/cli/build.ts'])

rmSync(work, { recursive: true, force: true })
const files = markdownFiles(docs)
for (const file of files) {
  if (dirname(file) === docs && relative(docs, file) !== 'README.md') {
    problems.push({
      file,
      line: 1,
      message:
        'Only the index, README.md, goes at the top of docs/. Move this page into tutorials/, how-to/, reference/ or explanation/.',
    })
  }
  const index = resolve(docs, 'README.md')
  const back = `[Back to the documentation](${relative(dirname(file), index).replaceAll('\\', '/')})`
  const lines = readFileSync(file, 'utf8').trimEnd().split('\n')
  if (file !== index && lines.at(-1) !== back) {
    problems.push({ file, line: lines.length, message: `The page should end with a link back to the index:\n${back}` })
  }
}
const all = units(files)
let count = 0
for (const [index, unit] of all.entries()) {
  const folder = resolve(work, String(index))
  mkdirSync(folder, { recursive: true })
  const sourceDirectories =
    unit.schema === null ? [resolve(examples, 'src')] : generate(unit, folder) ? [resolve(folder, 'generated')] : null
  if (sourceDirectories !== null) {
    await compileUnit(unit, folder, sourceDirectories)
  }
  checkFormat(unit)
  count += unit.modules.reduce((sum, module) => sum + module.pieces.length, 0)
}
await checkOptions()

if (problems.length > 0) {
  for (const problem of problems) {
    console.error(`\n${relative(root, problem.file)}:${problem.line}: ${problem.message}`)
  }
  console.error(`\nFAILURE: ${problems.length} ${problems.length === 1 ? 'problem' : 'problems'} in the documentation.`)
  process.exit(1)
}
console.log(`SUCCESS: ${count} Elm blocks in ${files.length} pages compile and are formatted.`)
