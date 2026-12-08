module Gen.Graphql.Operation exposing ( moduleName_, annotation_ )

{-|
# Generated bindings for Graphql.Operation

@docs moduleName_, annotation_
-}


import Elm.Annotation as Type


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Operation" ]


annotation_ :
    { rootMutation : Type.Annotation
    , rootQuery : Type.Annotation
    , rootSubscription : Type.Annotation
    }
annotation_ =
    { rootMutation = Type.namedWith [ "Graphql", "Operation" ] "RootMutation" []
    , rootQuery = Type.namedWith [ "Graphql", "Operation" ] "RootQuery" []
    , rootSubscription =
        Type.namedWith [ "Graphql", "Operation" ] "RootSubscription" []
    }