module ElmApi.Print exposing (CanonicalType(..), canonical, print, variableNames)

{-| Type annotations in a canonical form, which does not depend on how the code
is written.

Two annotations that mean the same type print the same text:

  - every type name is resolved to the module that defines it;
  - the types that every module can use without an import (`Int`, `List`,
    `Maybe`…) print without their module, the others with it;
  - the fields of a record are sorted, since their order does not matter;
  - type variables can be renamed in order of appearance, with
    `variableNames`.

@docs CanonicalType, canonical, print, variableNames

-}

import Dict exposing (Dict)
import Elm.Syntax.ModuleName exposing (ModuleName)
import Elm.Syntax.Node as Node exposing (Node)
import Elm.Syntax.TypeAnnotation exposing (TypeAnnotation(..))
import ElmApi.Resolve as Resolve


{-| A type with every name resolved.
-}
type CanonicalType
    = Variable String
    | Named ( ModuleName, String ) (List CanonicalType)
    | Unit
    | Tuple (List CanonicalType)
    | Record (Maybe String) (List ( String, CanonicalType ))
    | Function CanonicalType CanonicalType


{-| Resolves every name of an annotation, with the context of its file.
-}
canonical : Resolve.Context -> Node TypeAnnotation -> Result String CanonicalType
canonical context annotation =
    case Node.value annotation of
        GenericType name ->
            Ok (Variable name)

        Typed name arguments ->
            Result.map2 Named
                (Node.value name |> Resolve.typeName context)
                (arguments |> List.map (canonical context) |> combine)

        Elm.Syntax.TypeAnnotation.Unit ->
            Ok Unit

        Tupled items ->
            items |> List.map (canonical context) |> combine |> Result.map Tuple

        Elm.Syntax.TypeAnnotation.Record fields ->
            Result.map (Record Nothing) (canonicalFields context fields)

        GenericRecord extended fields ->
            canonicalFields context (Node.value fields)
                |> Result.map (Node.value extended |> Just |> Record)

        FunctionTypeAnnotation from to ->
            Result.map2 Function (canonical context from) (canonical context to)


canonicalFields : Resolve.Context -> List (Node ( Node String, Node TypeAnnotation )) -> Result String (List ( String, CanonicalType ))
canonicalFields context fields =
    fields
        |> List.map
            (\field ->
                let
                    ( name, type_ ) =
                        Node.value field
                in
                canonical context type_
                    |> Result.map (Node.value name |> Tuple.pair)
            )
        |> combine
        |> Result.map (List.sortBy Tuple.first)


combine : List (Result e a) -> Result e (List a)
combine =
    List.foldr (Result.map2 (::)) (Ok [])


{-| Renames the type variables to `a`, `b`, `c`… in the order they first appear,
after the ones that `declared` lists, which keep their order. Names given by
hand, such as `decodesTo`, do not change the type, so they do not show.
-}
variableNames : List String -> List CanonicalType -> ( List String, List CanonicalType )
variableNames declared types =
    let
        order : List String
        order =
            unique (declared ++ List.concatMap variables types)

        names : Dict String String
        names =
            Dict.fromList (List.indexedMap (\index name -> ( name, letters index )) order)

        rename : String -> String
        rename name =
            Dict.get name names |> Maybe.withDefault name
    in
    ( List.map rename declared, List.map (mapVariables rename) types )


variables : CanonicalType -> List String
variables type_ =
    case type_ of
        Variable name ->
            [ name ]

        Named _ arguments ->
            List.concatMap variables arguments

        Unit ->
            []

        Tuple items ->
            List.concatMap variables items

        Record extended fields ->
            Maybe.withDefault [] (Maybe.map List.singleton extended) ++ List.concatMap (Tuple.second >> variables) fields

        Function from to ->
            variables from ++ variables to


mapVariables : (String -> String) -> CanonicalType -> CanonicalType
mapVariables f type_ =
    case type_ of
        Variable name ->
            Variable (f name)

        Named name arguments ->
            List.map (mapVariables f) arguments |> Named name

        Unit ->
            Unit

        Tuple items ->
            List.map (mapVariables f) items |> Tuple

        Record extended fields ->
            fields
                |> List.map (Tuple.mapSecond (mapVariables f))
                |> Record (Maybe.map f extended)

        Function from to ->
            Function (mapVariables f from) (mapVariables f to)


unique : List String -> List String
unique =
    List.foldl
        (\name seen ->
            if List.member name seen then
                seen

            else
                seen ++ [ name ]
        )
        []


{-| `a`, `b`… `z`, then `a1`, `b1`…
-}
letters : Int -> String
letters index =
    let
        letter : Char
        letter =
            Char.toCode 'a' + modBy 26 index |> Char.fromCode

        cycle : String
        cycle =
            if index < 26 then
                ""

            else
                String.fromInt (index // 26)
    in
    String.cons letter cycle


{-| The text of a type.
-}
print : CanonicalType -> String
print type_ =
    case type_ of
        Function from to ->
            printArgument from ++ " -> " ++ print to

        _ ->
            printApplication type_


{-| A type that can be the argument of a function type without parentheses.
-}
printArgument : CanonicalType -> String
printArgument type_ =
    case type_ of
        Function _ _ ->
            "(" ++ print type_ ++ ")"

        _ ->
            printApplication type_


printApplication : CanonicalType -> String
printApplication type_ =
    case type_ of
        Named name ((_ :: _) as arguments) ->
            String.join " " (printName name :: List.map printAtom arguments)

        _ ->
            printAtom type_


{-| A type that can be the argument of a type application without parentheses.
-}
printAtom : CanonicalType -> String
printAtom type_ =
    case type_ of
        Variable name ->
            name

        Named name [] ->
            printName name

        Named _ _ ->
            "(" ++ printApplication type_ ++ ")"

        Unit ->
            "()"

        Tuple items ->
            "( " ++ String.join ", " (List.map print items) ++ " )"

        Record extended fields ->
            let
                body : String
                body =
                    String.join ", " (List.map (\( name, field ) -> name ++ " : " ++ print field) fields)
            in
            case ( extended, fields ) of
                ( Nothing, [] ) ->
                    "{}"

                ( Nothing, _ ) ->
                    "{ " ++ body ++ " }"

                ( Just name, _ ) ->
                    "{ " ++ name ++ " | " ++ body ++ " }"

        Function _ _ ->
            "(" ++ print type_ ++ ")"


printName : ( ModuleName, String ) -> String
printName ( moduleName, name ) =
    if List.member ( moduleName, name ) withoutModule then
        name

    else
        String.join "." (moduleName ++ [ name ])


withoutModule : List ( ModuleName, String )
withoutModule =
    [ ( [ "Basics" ], "Int" )
    , ( [ "Basics" ], "Float" )
    , ( [ "Basics" ], "Bool" )
    , ( [ "Basics" ], "Order" )
    , ( [ "Basics" ], "Never" )
    , ( [ "List" ], "List" )
    , ( [ "Maybe" ], "Maybe" )
    , ( [ "Result" ], "Result" )
    , ( [ "String" ], "String" )
    , ( [ "Char" ], "Char" )
    , ( [ "Platform" ], "Program" )
    , ( [ "Platform", "Cmd" ], "Cmd" )
    , ( [ "Platform", "Sub" ], "Sub" )
    ]
