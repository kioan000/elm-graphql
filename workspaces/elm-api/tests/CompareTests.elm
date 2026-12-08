module CompareTests exposing (all)

import ElmApi.Compare as Compare
import Expect exposing (Expectation)
import Test exposing (Test, describe, test)


all : Test
all =
    describe "ElmApi.Compare.sameModule"
        [ describe "the same program written in different ways" sameCases
        , describe "programs that differ" differentCases
        , describe "IgnoreModuleDocumentation"
            [ test "leaves out the documentation of the module" <|
                \() ->
                    Compare.sameModule { options | documentation = Compare.IgnoreModuleDocumentation }
                        "module A exposing (f)\n\n{-| One.\n@docs f\n-}\n\nf = 1\n"
                        "module A exposing (f)\n\nf = 1\n"
                        |> Expect.equal (Ok ())
            , test "compares the documentation of declarations" <|
                \() ->
                    Compare.sameModule { options | documentation = Compare.IgnoreModuleDocumentation }
                        (module_ "{-| One. -}\nf = 1")
                        (module_ "{-| Two. -}\nf = 1")
                        |> expectErr
            ]
        , test "a difference names the module, the declaration and the smallest part that differs" <|
            \() ->
                Compare.sameModule options
                    (module_ "f x = [ x, String.length \"ab\" ]")
                    (module_ "f x = [ x, String.length \"ba\" ]")
                    |> Expect.equal (Err "A.f: the code differs.\n    expected: \"ab\"\n    actual:   \"ba\"")
        ]


options : Compare.Options
options =
    { knownTypes = [], documentation = Compare.CompareDocumentation }


{-| A module A that exposes everything and imports Json.Decode as Decode.
-}
module_ : String -> String
module_ declarations =
    "module A exposing (..)\n\nimport Json.Decode as Decode\n\n" ++ declarations ++ "\n"


same : String -> String -> String -> Test
same description expected actual =
    test description <|
        \() ->
            Compare.sameModule options (module_ expected) (module_ actual)
                |> Expect.equal (Ok ())


different : String -> String -> String -> Test
different description expected actual =
    test description <|
        \() ->
            Compare.sameModule options (module_ expected) (module_ actual)
                |> expectErr


expectErr : Result String () -> Expectation
expectErr result =
    case result of
        Err _ ->
            Expect.pass

        Ok () ->
            Expect.fail "The two programs should differ."


sameCases : List Test
sameCases =
    [ test "names written through different imports" <|
        \() ->
            Compare.sameModule options
                "module A exposing (f)\n\nimport Json.Decode as Decode\n\nf = Decode.string\n"
                "module A exposing (f)\n\nimport Json.Decode\n\nf = Json.Decode.string\n"
                |> Expect.equal (Ok ())
    , test "imports in another order and with other aliases" <|
        \() ->
            Compare.sameModule options
                "module A exposing (f)\n\nimport Json.Decode as D\nimport Json.Encode as E\n\nf = ( D.string, E.null )\n"
                "module A exposing (f)\n\nimport Json.Encode\nimport Json.Decode exposing (string)\n\nf = ( string, Json.Encode.null )\n"
                |> Expect.equal (Ok ())
    , same "declarations in another order"
        "a = 1\n\nb = 2"
        "b = 2\n\na = 1"
    , test "exposing (..) and the list of every declaration" <|
        \() ->
            Compare.sameModule options
                "module A exposing (..)\n\ntype T = T\n\na = 1\n"
                "module A exposing (T(..), a)\n\ntype T = T\n\na = 1\n"
                |> Expect.equal (Ok ())
    , same "parentheses"
        "f x = (String.length (x))"
        "f x = String.length x"
    , same "a pipeline and an application"
        "f x = x |> String.left 2 |> String.length"
        "f x = String.length (String.left 2 x)"
    , same "<| and an application"
        "f x = String.length <| String.left 2 x"
        "f x = String.length (String.left 2 x)"
    , same "nested applications"
        "f x = (String.left 2) x"
        "f x = String.left 2 x"
    , same "names of local variables"
        "f object____ = \\value -> ( object____, value )"
        "f obj = \\v -> ( obj, v )"
    , same "arguments and lambdas"
        "f x y = x + y"
        "f = \\x -> \\y -> x + y"
    , same "the order of the fields of a record"
        "f = { b = 1, a = 2 }"
        "f = { a = 2, b = 1 }"
    , same "a hexadecimal and a decimal literal"
        "f = 0x10"
        "f = 16"
    , same "a negative literal"
        "f = -1"
        "f = (-1)"
    , same "escapes in strings"
        "f = \"a\\u{0022}b\""
        "f = \"a\\\"b\""
    , same "the variables of a type annotation"
        "f : List decodesTo -> List decodesTo\nf x = x"
        "f : List a -> List a\nf x = x"
    , same "an empty documentation comment and none"
        "{-| -}\nf = 1"
        "f = 1"
    , same "access to a field and its accessor"
        "f r = r.name"
        "f r = r |> .name"
    , same "an accessor alone and its lambda"
        "f = List.map .name"
        "f = List.map (\\r -> r.name)"
    , same "an accessor applied and the access"
        "f r = .name r"
        "f r = r.name"
    , same "a composition and its lambda"
        "f = String.trim >> String.length"
        "f = \\s -> String.length (String.trim s)"
    , same "a composition to the left and its lambda"
        "f = String.length << String.trim"
        "f = \\s -> String.length (String.trim s)"
    , same "a chain of compositions and one lambda"
        "f = String.trim >> String.toUpper >> String.length"
        "f = \\s -> String.length (String.toUpper (String.trim s))"
    , same "a chain of compositions to the left and one lambda"
        "f = String.length << String.toUpper << String.trim"
        "f = \\s -> String.length (String.toUpper (String.trim s))"
    , same "a composition with Basics.identity"
        "f = Basics.identity >> String.length"
        "f = \\s -> String.length s"
    , same "an application of identity"
        "f x = identity x"
        "f x = x"
    , same "a composition in a function with arguments"
        "f n = String.left n >> String.length"
        "f n s = String.length (String.left n s)"
    , same "a composition of a lambda and the lambda written in its place"
        "f = (\\y -> String.trim y) >> String.length"
        "f = \\s -> String.length ((\\y -> String.trim y) s)"
    , same "a composition of an accessor, as in the generated Scalar"
        "type C = C { encoder : Int -> Int }\n\nu g (C c) = (c |> g |> .encoder) >> negate"
        "type C = C { encoder : Int -> Int }\n\nu g (C c) v = negate ((g c).encoder v)"
    , same "documentation with other spaces and line breaks"
        "{-| Some  text\nhere. -}\nf = 1"
        "{-| Some text here.\n-}\nf = 1"
    ]


differentCases : List Test
differentCases =
    [ different "a string" "f = \"a\"" "f = \"b\""
    , different "a module" "f = Decode.string" "f = Decode.int"
    , different "the order of the branches of a case"
        "f x = case x of\n    1 -> 1\n    _ -> 2"
        "f x = case x of\n    _ -> 2\n    1 -> 1"
    , different "an operator" "f x = x + 1" "f x = x - 1"
    , different "the order of arguments" "f x y = ( x, y )" "f x y = ( y, x )"
    , different "a composition in the other order"
        "f = String.trim >> String.length"
        "f = \\s -> String.trim (String.length s)"
    , different "the field of an accessor"
        "f r = r.name"
        "f r = r |> .age"
    , different "an accessor and the lambda of another field"
        "f = List.map .name"
        "f = List.map (\\r -> r.age)"
    , different "a lambda and the function it applies" "f = \\x -> String.length x" "f = String.length"
    , different "a type annotation" "f : Int\nf = 1" "f : Float\nf = 1"
    , different "the documentation" "{-| One. -}\nf = 1" "{-| Two. -}\nf = 1"
    , different "a missing declaration" "a = 1\n\nb = 2" "a = 1"
    , test "what the module exposes" <|
        \() ->
            Compare.sameModule options
                "module A exposing (T(..))\n\ntype T = T\n"
                "module A exposing (T)\n\ntype T = T\n"
                |> expectErr
    ]
