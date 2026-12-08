module Graphql.Generator.Fragments exposing (Fragment, declarations)

{-| The fragments of a union or an interface: a record with a selection for
each type it can be, `fragments`, which selects one of them, and
`maybeFragments`, which selects none, for a record update that adds some.
-}

import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Op
import Gen.Graphql.Internal.Builder.Object as Object
import Gen.Graphql.SelectionSet as SelectionSet
import Graphql.Parser.ClassCaseName as ClassCaseName exposing (ClassCaseName)


{-| A type that a union or an interface can be: its name, and the module and
name of its scope type, such as `Api.Object` and `Human`.
-}
type alias Fragment =
    { name : ClassCaseName
    , scope : ( List String, String )
    }


{-| The declarations of the fragments, in one group of the documentation of the
module. `documentation` is the one of `fragments`, and `scope` the scope type
of the union or the interface itself.
-}
declarations : { documentation : String, scope : ( List String, String ) } -> List Fragment -> List Elm.Declaration
declarations { documentation, scope } fragments_ =
    [ Elm.group
        [ fragmentsAlias fragments_
        , fragments documentation scope fragments_
        , maybeFragments fragments_
        ]
    ]


fieldName : Fragment -> String
fieldName fragment =
    "on" ++ ClassCaseName.normalized fragment.name


selectionSet : Type.Annotation -> ( List String, String ) -> Type.Annotation
selectionSet decodesTo ( moduleName, name ) =
    SelectionSet.annotation_.selectionSet decodesTo (Type.named moduleName name)


{-| `Fragments decodesTo`: a selection for each type.
-}
fragmentsAlias : List Fragment -> Elm.Declaration
fragmentsAlias fragments_ =
    fragments_
        |> List.map (\fragment -> ( fieldName fragment, selectionSet (Type.var "decodesTo") fragment.scope ))
        |> Type.record
        |> Elm.aliasWith "Fragments" [ "decodesTo" ]
        |> Elm.expose


fragments : String -> ( List String, String ) -> List Fragment -> Elm.Declaration
fragments documentation scope fragments_ =
    Elm.fn (Elm.Arg.var "selections____")
        (\selections ->
            fragments_
                |> List.map (\fragment -> Object.buildFragment (ClassCaseName.raw fragment.name) (Elm.get (fieldName fragment) selections))
                |> Object.exhaustiveFragmentSelection
        )
        |> Elm.withType
            (Type.function [ Type.namedWith [] "Fragments" [ Type.var "decodesTo" ] ]
                (selectionSet (Type.var "decodesTo") scope)
            )
        |> Elm.declaration "fragments"
        |> Elm.withDocumentation documentation
        |> Elm.expose


{-| The selection of a type that the user does not handle: nothing.
-}
maybeFragments : List Fragment -> Elm.Declaration
maybeFragments fragments_ =
    fragments_
        |> List.map (\fragment -> ( fieldName fragment, nothingSelection ))
        |> Elm.record
        |> Elm.withType (Type.namedWith [] "Fragments" [ Type.maybe (Type.var "decodesTo") ])
        |> Elm.declaration "maybeFragments"
        |> Elm.withDocumentation "Can be used to create a non-exhaustive set of fragments by using the record\nupdate syntax to add `SelectionSet`s for the types you want to handle."
        |> Elm.expose


nothingSelection : Elm.Expression
nothingSelection =
    SelectionSet.empty
        |> Elm.Op.pipe (Elm.apply SelectionSet.values_.map [ Elm.fn Elm.Arg.ignore (\_ -> Elm.nothing) ])
