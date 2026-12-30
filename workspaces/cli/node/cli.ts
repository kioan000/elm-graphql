#!/usr/bin/env node

// The elm-graphql command. program.ts defines its options and what it does.

import { exitWithError, program } from './program.ts'

program
  .parseAsync()
  .catch((error: unknown) =>
    exitWithError('Unexpected error', error instanceof Error ? (error.stack ?? error.message) : String(error))
  )
