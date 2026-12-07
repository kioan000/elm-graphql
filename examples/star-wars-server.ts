// A Star Wars GraphQL server that runs in the browser, in place of the demo
// server that the examples used to call (elm-graphql.onrender.com, which no
// longer answers).
//
// It uses graphql-js with the Star Wars schema of the repository, so it runs the
// real documents that elm-graphql serializes and answers in the shape that the
// generated decoders expect. Two things use it:
//
// - star-wars-worker.ts, a service worker that answers the HTTP requests of the
//   examples to /graphql with `runOperation`;
// - the Star Chat example, through ports, for its subscription (`connect`) and
//   its mutation (`runOperation`). It also makes other characters speak now and
//   then (`startChatter`).
//
// The worker and the page each run their own copy of this module, so they do not
// share state: a chat message sent through HTTP would not reach the chat.

import {
  buildClientSchema,
  execute,
  type ExecutionResult,
  type GraphQLError,
  type IntrospectionQuery,
  isEnumType,
  parse,
  subscribe,
  validate,
} from 'graphql'
import introspection from '../schemas/starwars-schema.json'

// The file comes from an older introspection query: its root types have no
// `kind`. buildClientSchema reads only their names, so the cast is safe.
const schema = buildClientSchema((introspection as unknown as { data: IntrospectionQuery }).data)

// DATA

type Episode = 'NEWHOPE' | 'EMPIRE' | 'JEDI'

type Character = {
  // graphql-js finds the type of an interface or union member here.
  __typename: 'Human' | 'Droid'
  id: string
  name: string
  appearsIn: Episode[]
  friends: () => Character[]
  avatarUrl: string
  homePlanet?: string | null
  primaryFunction?: string | null
}

/** An avatar drawn as an SVG data URL, so the examples need no image server. */
function avatar(name: string, color: string): string {
  const svg =
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40">` +
    `<circle cx="20" cy="20" r="20" fill="${color}"/>` +
    `<text x="20" y="26" font-family="sans-serif" font-size="18" fill="white" text-anchor="middle">${name.charAt(0)}</text>` +
    `</svg>`
  return `data:image/svg+xml,${encodeURIComponent(svg)}`
}

const allEpisodes: Episode[] = ['NEWHOPE', 'EMPIRE', 'JEDI']

type CharacterData = Omit<Character, 'friends' | 'avatarUrl'> & { friendIds: string[]; color: string }

// The characters of the graphql-js Star Wars example.
const characterData: CharacterData[] = [
  {
    __typename: 'Human',
    id: '1000',
    name: 'Luke Skywalker',
    appearsIn: allEpisodes,
    homePlanet: 'Tatooine',
    friendIds: ['1002', '1003', '2000', '2001'],
    color: '#2563eb',
  },
  {
    __typename: 'Human',
    id: '1001',
    name: 'Darth Vader',
    appearsIn: allEpisodes,
    homePlanet: 'Tatooine',
    friendIds: ['1004'],
    color: '#111827',
  },
  {
    __typename: 'Human',
    id: '1002',
    name: 'Han Solo',
    appearsIn: allEpisodes,
    homePlanet: null,
    friendIds: ['1000', '1003', '2001'],
    color: '#b45309',
  },
  {
    __typename: 'Human',
    id: '1003',
    name: 'Leia Organa',
    appearsIn: allEpisodes,
    homePlanet: 'Alderaan',
    friendIds: ['1000', '1002', '2000', '2001'],
    color: '#be185d',
  },
  {
    __typename: 'Human',
    id: '1004',
    name: 'Wilhuff Tarkin',
    appearsIn: ['NEWHOPE'],
    homePlanet: null,
    friendIds: ['1001'],
    color: '#4b5563',
  },
  {
    __typename: 'Droid',
    id: '2000',
    name: 'C-3PO',
    appearsIn: allEpisodes,
    primaryFunction: 'Protocol',
    friendIds: ['1000', '1002', '1003', '2001'],
    color: '#ca8a04',
  },
  {
    __typename: 'Droid',
    id: '2001',
    name: 'R2-D2',
    appearsIn: allEpisodes,
    primaryFunction: 'Astromech',
    friendIds: ['1000', '1002', '1003'],
    color: '#0891b2',
  },
]

const characters: Character[] = characterData.map(({ friendIds, color, ...character }) => ({
  ...character,
  avatarUrl: avatar(character.name, color),
  friends: () => friendIds.flatMap((id) => findCharacter(id) ?? []),
}))

function findCharacter(id: unknown): Character | undefined {
  return characters.find((character) => character.id === String(id))
}

const phraseType = schema.getType('Phrase')
const phrases: string[] = isEnumType(phraseType) ? phraseType.getValues().map((value) => value.name) : []

const greetings: Record<string, string> = { EN: 'Hello', ES: 'Hola', NO: 'Hei' }

// CHAT

type ChatMessage = { phrase: string; character: Character | null }

/** The open subscriptions: each one gets every published message. */
const listeners = new Set<(message: ChatMessage) => void>()

function publish(message: ChatMessage): void {
  listeners.forEach((listener) => listener(message))
}

/**
 * A stream of the published messages, for one subscription. It ends when the
 * signal aborts, even while it waits for a message: the `return()` of an async
 * generator would wait for the next message, and deliver it, before ending.
 */
async function* messages(signal: AbortSignal): AsyncGenerator<{ newMessage: ChatMessage }> {
  const queue: ChatMessage[] = []
  let wake: (() => void) | null = null
  const listener = (message: ChatMessage) => {
    queue.push(message)
    wake?.()
  }
  listeners.add(listener)
  signal.addEventListener('abort', () => {
    listeners.delete(listener)
    wake?.()
  })
  try {
    while (!signal.aborted) {
      const next = queue.shift()
      if (next === undefined) {
        await new Promise<void>((resolve) => (wake = resolve))
        wake = null
      } else {
        yield { newMessage: next }
      }
    }
  } finally {
    listeners.delete(listener)
  }
}

// RESOLVERS

let counter = 0

/** The fields of the query and mutation types. graphql-js calls a function with its arguments. */
const rootValue = {
  now: () => Date.now(),
  today: () => new Date().toISOString().slice(0, 10),
  hello: () => 'Hello from the simulated Star Wars server!',
  forcedError: () => {
    throw new Error('This field always fails, to show how errors come back.')
  },
  human: ({ id }: { id: string }) => {
    const character = findCharacter(id)
    return character?.__typename === 'Human' ? character : null
  },
  droid: ({ id }: { id: string }) => {
    const character = findCharacter(id)
    return character?.__typename === 'Droid' ? character : null
  },
  // As in the graphql-js example: Luke for The Empire Strikes Back, R2-D2 otherwise.
  hero: ({ episode }: { episode?: Episode | null }) => findCharacter(episode === 'EMPIRE' ? '1000' : '2001'),
  heroUnion: ({ episode }: { episode?: Episode | null }) => findCharacter(episode === 'EMPIRE' ? '1000' : '2001'),
  greet: ({
    input,
  }: {
    input: { name: string; options?: { prefix?: string | null } | null; language?: string | null }
  }) => `${greetings[input.language ?? 'EN'] ?? 'Hello'}, ${input.options?.prefix ?? ''}${input.name}!`,
  increment: () => ++counter,
  sendMessage: ({ phrase, characterId }: { phrase: string; characterId: string }): ChatMessage => {
    const message = { phrase, character: findCharacter(characterId) ?? null }
    publish(message)
    return message
  },
}

// OPERATIONS

/** A GraphQL request, as clients send it over HTTP. */
export type GraphqlRequest = {
  query: string
  variables?: Record<string, unknown> | null
  operationName?: string | null
}

/** Runs a query or a mutation and returns its JSON response. */
export async function runOperation({ query, variables, operationName }: GraphqlRequest): Promise<ExecutionResult> {
  let document
  try {
    document = parse(query)
  } catch (error) {
    return { errors: [error as GraphQLError] }
  }
  const errors = validate(schema, document)
  if (errors.length > 0) {
    return { errors }
  }
  return execute({ schema, document, rootValue, variableValues: variables, operationName })
}

/** What the page sees of a connection. */
export type ConnectionEvents = {
  onStatus: (status: 'connected' | 'reconnecting') => void
  onData: (result: ExecutionResult) => void
}

/**
 * Opens a subscription with a document, after a short delay, as a socket would.
 * The result can drop the connection: the subscription then misses the messages
 * sent while it reconnects, as with a real server.
 */
export function connect(document: string, events: ConnectionEvents): { drop: () => void } {
  let connection = new AbortController()

  async function open(signal: AbortSignal): Promise<void> {
    const ast = parse(document)
    const errors = validate(schema, ast)
    if (errors.length > 0) {
      events.onData({ errors })
      return
    }
    const result = await subscribe({ schema, document: ast, subscribeFieldResolver: () => messages(signal) })
    if (!(Symbol.asyncIterator in result)) {
      events.onData(result)
      return
    }
    events.onStatus('connected')
    for await (const next of result) {
      events.onData(next)
    }
  }

  setTimeout(() => void open(connection.signal), 600)

  return {
    drop() {
      connection.abort()
      connection = new AbortController()
      const signal = connection.signal
      events.onStatus('reconnecting')
      setTimeout(() => void open(signal), 2500)
    },
  }
}

/** Makes a random character say a random phrase every few seconds. */
export function startChatter(): void {
  const speak = () => {
    const speaker = characters[Math.floor(Math.random() * characters.length)]!
    const phrase = phrases[Math.floor(Math.random() * phrases.length)]!
    publish({ phrase, character: speaker })
    setTimeout(speak, 4000 + Math.random() * 6000)
  }
  setTimeout(speak, 3000)
}
