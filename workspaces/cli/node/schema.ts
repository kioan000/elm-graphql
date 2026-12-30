// Reads the schema that the generator starts from: the JSON of an introspection
// query, which a server answers or a file holds, or a schema in the GraphQL schema
// language, which graphql-js turns into that JSON.

import { existsSync, readFileSync } from 'node:fs'
import { Result } from '@elm-toolkit/cli-lib'
import { buildSchema, introspectionFromSchema } from 'graphql'
import type { GenerateError } from './generate-error.ts'
import { introspectionQuery } from './introspection-query.ts'

/** Where the schema comes from. */
export type SchemaSource =
  /**
   * A GraphQL server, which gets the introspection query in a POST request with
   * `headers`. With `excludeDeprecated`, the query leaves out the deprecated fields
   * and enum values.
   */
  | {
      readonly excludeDeprecated?: boolean
      readonly headers?: Readonly<Record<string, string>>
      readonly type_: 'Url'
      readonly url: string
    }
  /** A file with the JSON result of an introspection query, with or without its `data` field. */
  | { readonly file: string; readonly type_: 'IntrospectionFile' }
  /** A file with the schema in the GraphQL schema language, or with the JSON of an introspection query. */
  | { readonly file: string; readonly type_: 'SchemaFile' }

/** The introspection JSON in a parsed file: the content of `data` when there is one. */
function introspectionIn(json: unknown): unknown {
  return typeof json === 'object' && json !== null && 'data' in json && hasSchema(json.data) ? json.data : json
}

function hasSchema(json: unknown): boolean {
  return typeof json === 'object' && json !== null && '__schema' in json
}

/** The message of an exception, or the value as text. */
function messageOf(caught: unknown): string {
  return caught instanceof Error ? caught.message : String(caught)
}

/** Reads a file of the schema; a missing file is its own error. */
function readSchemaFile(file: string): Result<GenerateError, string> {
  if (!existsSync(file)) {
    return Result.Err({ file, type_: 'SchemaFileNotFound' })
  }
  return Result.fromAttempt(() => readFileSync(file, 'utf8')).mapError((caught): GenerateError => ({
    cause: messageOf(caught),
    file,
    original: caught,
    type_: 'SchemaFileNotRead',
  }))
}

function fromIntrospectionFile(file: string): Result<GenerateError, unknown> {
  return readSchemaFile(file).andThen((text) =>
    Result.fromAttempt((): unknown => JSON.parse(text))
      .map(introspectionIn)
      .mapError((caught): GenerateError => ({ cause: messageOf(caught), file, type_: 'IntrospectionFileNotJson' }))
  )
}

function fromSchemaFile(file: string): Result<GenerateError, unknown> {
  return readSchemaFile(file).andThen((text) => {
    const json = Result.fromAttempt((): unknown => JSON.parse(text)).map(introspectionIn)
    if (json.type_ === 'Ok' && hasSchema(json.value)) {
      return Result.Ok(json.value)
    }
    // Not the JSON of an introspection query: the GraphQL schema language.
    return Result.fromAttempt((): unknown =>
      JSON.parse(JSON.stringify(introspectionFromSchema(buildSchema(text))))
    ).mapError((caught): GenerateError => ({ cause: messageOf(caught), file, type_: 'SchemaFileInvalid' }))
  })
}

/** Sends the introspection query to a server, and returns the `data` of its answer. */
async function fromUrl(
  source: Extract<SchemaSource, { type_: 'Url' }>,
  oneOf: boolean
): Promise<Result<GenerateError, unknown>> {
  const { url } = source
  const response = await Result.fromPromise(
    fetch(url, {
      method: 'POST',
      headers: { 'content-type': 'application/json', accept: 'application/json', ...source.headers },
      body: JSON.stringify({
        query: introspectionQuery({ oneOf }),
        variables: { includeDeprecated: source.excludeDeprecated !== true },
      }),
    })
  )
  if (response.type_ === 'Err') {
    const caught = response.error
    // fetch reports the reason, such as ECONNREFUSED, as the cause of its error.
    const reason = caught instanceof Error && caught.cause instanceof Error ? caught.cause : caught
    return Result.Err({ cause: messageOf(reason), original: caught, type_: 'ServerUnreachable', url })
  }
  const { status, ok } = response.value
  const answer = await Result.fromPromise(response.value.text())
  if (answer.type_ === 'Err') {
    return Result.Err({ cause: messageOf(answer.error), original: answer.error, type_: 'ServerUnreachable', url })
  }
  const text = answer.value
  const json = Result.fromAttempt((): unknown => JSON.parse(text))
  // JSON can also be null, a number or a string, which have no errors or data.
  if (json.type_ === 'Err' || typeof json.value !== 'object' || json.value === null) {
    return Result.Err({ oneOf, status, text: text.slice(0, 1000), type_: 'AnswerNotJson', url })
  }
  const body = json.value as { data?: unknown; errors?: unknown }
  if (!ok || body.errors !== undefined || body.data === undefined) {
    return Result.Err({ errors: body.errors ?? body, oneOf, status, type_: 'IntrospectionRejected', url })
  }
  return Result.Ok(body.data)
}

/**
 * Reads the schema from its source, as the JSON of an introspection query.
 *
 * @param source - the server or the file
 * @param oneOf - whether the query to a server asks which input objects have `@oneOf`
 * @returns the introspection JSON, or why it could not be read
 */
export async function readSchema(source: SchemaSource, oneOf: boolean): Promise<Result<GenerateError, unknown>> {
  switch (source.type_) {
    case 'Url':
      return fromUrl(source, oneOf)
    case 'IntrospectionFile':
      return fromIntrospectionFile(source.file)
    case 'SchemaFile':
      return fromSchemaFile(source.file)
  }
}
