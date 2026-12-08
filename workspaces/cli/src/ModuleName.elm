module ModuleName exposing (ModuleName, append, fromList, toList, toString)


type ModuleName
    = ModuleName (List String)


fromList : List String -> ModuleName
fromList =
    ModuleName


toList : ModuleName -> List String
toList (ModuleName moduleNameParts) =
    moduleNameParts


toString : ModuleName -> String
toString (ModuleName moduleNameParts) =
    moduleNameParts
        |> String.join "."


append : String -> ModuleName -> String
append string (ModuleName moduleNameParts) =
    moduleNameParts
        ++ [ string ]
        |> String.join "."
