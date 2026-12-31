# Requirements

## The command

| What       | Version         | Why                                                                                                                            |
| ---------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| Node       | 24              | The command is a Node program. Its `package.json` asks for `>= 24.15.0 < 25`.                                                  |
| elm-format | 0.8 or later    | The command formats the code it writes. Not needed with `--skip-elm-format`.                                                   |
| elm        | 0.19.1 or later | The command compiles the module of `--scalar-codecs` to check it. Not needed without that option, or with `--skip-validation`. |

The command finds elm-format and elm on the `PATH`. When they are dev
dependencies of your project, `npx elm-graphql` puts them there.

The command depends on two npm packages, `commander` and `graphql`.

## The generated code

The generated code needs the Elm package `dillonkearns/elm-graphql` 5.0.12,
from package.elm-lang.org, and `elm/json`. It works with Elm 0.19.

The Elm package depends on `elm/http`, `elm/url`,
`j-maas/elm-ordered-containers` and `lukewestby/elm-string-interpolate`.
`elm install` adds them to your `elm.json` as indirect dependencies. Add
`elm/http` as a direct dependency when your code uses the errors of
`Graphql.Http`, which contain `Http.Metadata`: see
[Troubleshooting](troubleshooting.md#map-given-key-is-not-an-element-in-the-map).

`elm-graphql --version` prints the version of the command and the version of
the Elm package that its code needs.

## A server

With a URL, the command sends the introspection query over HTTP POST, with the
header `content-type: application/json`. The query asks for `isOneOf`, which a
server that does not know `@oneOf` rejects. With such a server, pass
`--one-of-as-records`.

[Back to the documentation](../README.md)
