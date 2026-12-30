# Names

The command keeps the names of the schema where Elm accepts them, and changes
the others. The query that the code sends always uses the names of the schema.

## The rules

Types, modules, enum values and constructors start with a capital letter.
Fields, arguments and functions start with a lowercase letter. The command
changes a name in this order:

1. Leading underscores move to the end: `_id` becomes `id_`, and `__typename`
   becomes `typename__`.
2. A name in capitals is split at its underscores and written in class case:
   `READ_ONLY` becomes `ReadOnly`, and `NEWHOPE` becomes `Newhope`. Any other
   name keeps its letters and only changes its first one: `year_budget`
   becomes `Year_budget` as a type, and stays `year_budget` as a field.
3. A name that is only underscores starts with the word `Underscore` or
   `underscore`: the type `_` becomes `Underscore_`. So does a name with a
   digit after its leading underscores, because an Elm name cannot start with a
   digit: the field `_1` becomes `underscore1_`.
4. A field or an argument that is a reserved word of Elm gets an underscore at
   the end: `type` becomes `type_`. The reserved words are `as`, `case`,
   `else`, `exposing`, `if`, `import`, `in`, `infix`, `let`, `module`, `of`,
   `port`, `then`, `type` and `where`.

| In the schema          | In Elm         |
| ---------------------- | -------------- |
| type `User`            | `User`         |
| type `_Internal`       | `Internal_`    |
| type `_`               | `Underscore_`  |
| enum value `READ_ONLY` | `ReadOnly`     |
| enum value `Draft`     | `Draft`        |
| field `type`           | `type_`        |
| field `_id`            | `id_`          |
| field `year_budget`    | `year_budget`  |
| field `_1`             | `underscore1_` |

```graphql schema
type Query {
  item: Item!
}

type Item {
  type: String!
  _id: ID!
  year_budget: Int!
  state: State!
}

enum State {
  READ_ONLY
  Draft
}
```

```elm
import Api.Enum.State exposing (State(..))
import Api.Object.Item as Item
import Api.Query as Query
import Graphql.Operation exposing (RootQuery)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet)


type alias Item =
    { kind : String
    , budget : Int
    , editable : Bool
    }


item : SelectionSet Item RootQuery
item =
    Query.item
        (SelectionSet.map3 Item
            Item.type_
            Item.year_budget
            (Item.state |> SelectionSet.map ((/=) ReadOnly))
        )
```

## Fragments

The fields of the record of `fragments`, for an interface or a union, are `on`
followed by the name of each type in Elm: `onHuman`, `onDroid`.

## Constructors of @oneOf input objects

A constructor is the name of the input object, an underscore, and the name of
the field with a capital letter, following the rules above:

| Field of `SearchInput` | Constructor                                    | Why                                                          |
| ---------------------- | ---------------------------------------------- | ------------------------------------------------------------ |
| `type`                 | `SearchInput_Type`                             | `type` is reserved in Elm, but not as part of a longer name. |
| `_and`                 | `SearchInput_And_`                             | The leading underscore moves to the end.                     |
| `userId` and `user_id` | `SearchInput_UserId` and `SearchInput_User_id` | Two fields, two constructors.                                |
| `byId`                 | `SearchInput_ById`                             | The field `id` of `SearchInputBy` gives `SearchInputBy_Id`.  |

The underscore keeps constructors and types apart, but they can look alike:
`SearchInput_Circle` is a constructor, and `SearchInputCircle` can be the type
of another input object. It helps to expose only the constructors, and to write
the types with their module:

```graphql schema
type Query {
  search(input: SearchInput!): Int!
}

input SearchInput @oneOf {
  circle: SearchInputCircle
  square: Float
}

input SearchInputCircle {
  radius: Float!
}
```

```elm
import Api.InputObject as InputObject exposing (SearchInput(..))


circle : InputObject.SearchInputCircle
circle =
    { radius = 1.5 }


input : InputObject.SearchInput
input =
    SearchInput_Circle circle
```

A schema can also have an input object whose name is a constructor, such as
`SearchInput_Box` when `SearchInput` has a field `box`. `SearchInput_Box` is
then both the type and the constructor of the field:

- Write that input object as a record, as in `SearchInput_Box { side = 2 }`.
  You cannot build it with its values in order, as in `SearchInput_Box 2`,
  because the name belongs to the constructor of the field.
- If that input object also contains itself, the constructor that wraps its
  record gets an underscore at the end, such as `SearchInput_Tree_`. Use its
  `build` function to make one.

## Names that clash

Two names of the schema can become the same name in Elm. The command stops when
two fields of `@oneOf` input objects would get the same constructor, such as
`By_Id` of `Search` and `id` of `Search_By`, and names both:

```text
Some @oneOf fields would get the same constructor, and the generated code would not compile:

- Search_By_Id: By_Id of Search, and id of Search_By

Rename one of the fields in the schema, or use --one-of-as-records to generate records instead.
```

For the other names it does not check: the code it writes does not compile.
Examples are the types `B` and `B_`, the fields `_a` and `a_` of one type, or
the fields `user` and `User`. Rename one of them in the schema.

[Back to the documentation](../README.md)
