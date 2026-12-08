module ModuleName exposing (ModuleName, fromList, toList)


type ModuleName
    = ModuleName (List String)


fromList : List String -> ModuleName
fromList =
    ModuleName


toList : ModuleName -> List String
toList (ModuleName moduleNameParts) =
    moduleNameParts
