# Why the types of the answers are yours

The command generates a function for every field of the schema, but no type
for the answer of a query. You write the types, such as
`type alias Hero = { name : String, friends : List String }`, and combine the
fields into them with `SelectionSet.map2` and the other functions. The original
author of elm-graphql made this choice on purpose, and the fork keeps it.

The fields are the same for every program that uses a schema, so they can be
generated, and they cannot be wrong. How you put them together depends on your
program. The same object of the schema can become different types in different
pages, and a field can become a custom type with its own logic instead of a plain
`String`.

Generated types would decide these things for you. You would have to learn
what they look like instead of seeing how the data is wired, undo them when they
do not fit, and keep them apart from the types of the rest of your domain.

So elm-graphql gives you typed building blocks, and leaves the shape of your
data to you. Writing the types takes some work, and in exchange the code shows
how each field reaches your data. Elm makes the same choice for JSON: it does
not generate decoders from types.

[Back to the documentation](../README.md)
