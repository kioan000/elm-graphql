# elm-api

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

## The lines do not depend on how the code is written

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

## The parts

- [`src/ElmApi.elm`](src/ElmApi.elm): the lines of a module and of a set of
  files.
- [`src/ElmApi/Resolve.elm`](src/ElmApi/Resolve.elm): finds the module of a
  type name, from the imports of the file.
- [`src/ElmApi/Print.elm`](src/ElmApi/Print.elm): the canonical form of a type
  and its text.
- [`src/Main.elm`](src/Main.elm) and [`api.ts`](api.ts): run it from Node.
  `elmApi(folder)` compiles the program once, into `dist/`, and returns the lines
  of the `.elm` files under the folder.

It reads the code with [`stil4m/elm-syntax`](https://package.elm-lang.org/packages/stil4m/elm-syntax/latest/).
The parts in `src/ElmApi/` are meant to be reused by the tests that compare the
code of two generators.
