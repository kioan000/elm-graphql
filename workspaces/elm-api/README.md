# elm-api

Two tools for Elm code, both built on
[`stil4m/elm-syntax`](https://package.elm-lang.org/packages/stil4m/elm-syntax/latest/):

- **the API of a set of modules**, as lines of text, which the API snapshots
  of the generated code use;
- **a structural comparison**, which tells whether two versions of Elm code are
  the same program. The tests of the move of the generator to elm-codegen use it.

## The API

Reads the public API of a set of Elm modules and writes it as lines of text,
one for each value, type alias or custom type that the modules expose:

```
Swapi.Enum.Episode.toString : Swapi.Enum.Episode.Episode -> String
Swapi.Query.human : Swapi.Query.HumanRequiredArguments -> Graphql.SelectionSet.SelectionSet a Swapi.Object.Human -> Graphql.SelectionSet.SelectionSet (Maybe a) Graphql.Operation.RootQuery
type Swapi.Enum.Episode.Episode = Jedi | Empire | Newhope
type Swapi.Scalar.Codecs a b
```

`scripts/check-generated.ts` uses it to check that a change to the generator
keeps the API of the generated code. The snapshots are in
[`../end-to-end/api`](../end-to-end/api).

### The lines do not depend on how the code is written

Two versions of the same modules give the same lines when they expose the same
API, even if they differ in formatting, imports or order:

- every type name is resolved to the module that defines it, whatever import
  the file uses: `Decoder`, `Decode.Decoder` and `Json.Decode.Decoder` all give
  `Json.Decode.Decoder`;
- the types that every module can use without an import (`Int`, `String`,
  `List`, `Maybe`…) are written without their module;
- the fields of a record are sorted;
- type variables are renamed `a`, `b`, `c`… in the order they appear, so
  `decodesTo` and `a` give the same line;
- the lines are sorted.

Documentation comments are not part of the lines.

The tool reads the type annotations, without compiling the code. So every value
that a module exposes needs a type annotation, and a type in an annotation must
be defined in the file or imported by name: the tool fails otherwise, naming the
file. A type from an import with `exposing (..)` cannot be resolved, because only
the other module says what it exposes.

## The structural comparison

[`src/ElmApi/Compare.elm`](src/ElmApi/Compare.elm) compares two versions of a
module, or two sets of modules. They are the same program when they have the
same name, expose the same names, and declare the same values and types, with
the same annotations, bodies and documentation. The bodies are compared in the
canonical form of [`src/ElmApi/Canonical.elm`](src/ElmApi/Canonical.elm), which
does not depend on:

| What                                    | These are the same                        |
| --------------------------------------- | ----------------------------------------- |
| the imports                             | `Decode.string` and `Json.Decode.string`  |
| the order of imports and declarations   |                                           |
| `exposing (..)`                         | and the list of every declaration         |
| parentheses                             | `(f x)` and `f x`                         |
| `                                       | >`and`<                                   | `   | `x  | > f a`and`f a x` |
| nested applications                     | `(f a) b` and `f a b`                     |
| names of local variables                | `\object____ -> …` and `\obj -> …`        |
| arguments and lambdas                   | `f x y = …` and `f = \x -> \y -> …`       |
| the order of the fields of a record     | `{ b = 1, a = 2 }` and `{ a = 2, b = 1 }` |
| the way of writing a literal            | `0x10` and `16`, escapes in strings       |
| the variables of an annotation          | `List decodesTo` and `List a`             |
| spaces and line breaks of documentation |                                           |
| an empty documentation comment          | and no documentation                      |
| access to a field                       | `r.name` and `r \|> .name`                |
| an accessor alone                       | `.name` and `\r -> r.name`                |
| composition                             | `f >> g`, `g << f` and `\x -> g (f x)`    |
| `Basics.identity`                       | `identity x` and `x`                      |

Everything else is a difference, on purpose: the order of the branches of a
`case` or of the declarations of a `let`, `\x -> f x` against `f`. A new rule of equivalence is a decision: add it here with its
tests.

The last four rules exist because elm-codegen cannot write `>>`, `<<` or an
accessor such as `.name`: the generators written with it use a lambda and
`record.field` instead, and they are still the same program.

When two versions differ, the comparison names the module, the declaration and
the smallest part of the code that differs, in both versions.

Documentation can be left out: elm-format rewrites the Markdown of
documentation comments (it escapes `_`, puts URLs in `< >`, turns some brackets
into links), so formatted and unformatted code differ there. The GitHub code
with and without elm-format is the same program apart from that:
[`test/compare.test.ts`](test/compare.test.ts) checks it on its 600 modules.

The documentation of the module alone can be left out too: elm-codegen always
writes one, with the `@docs` of what the module exposes.

The tests of the generator compile these modules too
([`../cli/elm.json`](../cli/elm.json) lists `../elm-api/src` among its
source directories), and `tests/Migration.elm` there uses the comparison.

## The parts

- [`src/ElmApi.elm`](src/ElmApi.elm): the lines of a module and of a set of
  files.
- [`src/ElmApi/Resolve.elm`](src/ElmApi/Resolve.elm): finds the module of a
  type name, from the imports of the file.
- [`src/ElmApi/Print.elm`](src/ElmApi/Print.elm): the canonical form of a type
  and its text.
- [`src/ElmApi/Canonical.elm`](src/ElmApi/Canonical.elm) and
  [`src/ElmApi/Compare.elm`](src/ElmApi/Compare.elm): the structural
  comparison.
- [`src/ElmApi/Worker.elm`](src/ElmApi/Worker.elm) and [`api.ts`](api.ts): run
  it from Node. `elmApi(folder)` returns the API lines of the `.elm` files under
  a folder, and `elmDifferences(expected, actual)` the differences between two
  sets of files. The program is compiled once, into `dist/`.
