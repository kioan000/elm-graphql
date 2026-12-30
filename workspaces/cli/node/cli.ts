#!/usr/bin/env node

// The elm-graphql command. program.ts defines its options and what it does.

import { CliError } from '@elm-toolkit/cli-lib'
import { program, reportError } from './program.ts'

program
  .parseAsync()
  .catch((caught: unknown) => reportError('unexpected error', CliError.fromUnknown('the command stopped', caught)))
