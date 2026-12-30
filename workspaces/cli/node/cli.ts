#!/usr/bin/env node

// The elm-graphql command. program.ts defines its options and what it does.

import { CliError } from '@elm-toolkit/cli-lib'
import { CommanderError } from 'commander'
import { program, reportArgumentError, reportError } from './program.ts'

program
  .parseAsync()
  .catch((caught: unknown) =>
    caught instanceof CommanderError
      ? reportArgumentError(caught)
      : reportError('unexpected error', CliError.fromUnknown('the command stopped', caught))
  )
