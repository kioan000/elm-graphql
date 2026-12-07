port module Main exposing (main)

{-| Runs `ElmApi.extract` for Node: the files come in the flags, and the result
goes out through one of two ports. `api.ts` starts it.
-}

import ElmApi exposing (SourceFile)


port extracted : List String -> Cmd msg


port failed : List String -> Cmd msg


main : Program (List SourceFile) () ()
main =
    Platform.worker
        { init =
            \files ->
                ( ()
                , case ElmApi.extract files of
                    Ok lines ->
                        extracted lines

                    Err errors ->
                        failed errors
                )
        , update = \_ model -> ( model, Cmd.none )
        , subscriptions = \_ -> Sub.none
        }
