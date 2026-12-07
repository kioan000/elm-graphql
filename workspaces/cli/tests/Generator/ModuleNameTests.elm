module Generator.ModuleNameTests exposing (all)

import Expect
import Graphql.Generator.Context exposing (stub)
import Graphql.Generator.ModuleName as ModuleName
import Graphql.Parser.ClassCaseName as ClassCaseName
import Test exposing (Test, describe, test)


all : Test
all =
    describe "module name"
        [ test "use RootQuery module name" <|
            \() ->
                ModuleName.object
                    { stub
                        | query = "RootQueryType" |> ClassCaseName.build
                    }
                    (ClassCaseName.build "RootQueryType")
                    |> Expect.equal [ "RootQuery" ]
        ]
