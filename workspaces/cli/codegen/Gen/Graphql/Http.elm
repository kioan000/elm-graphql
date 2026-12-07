module Gen.Graphql.Http exposing
    ( moduleName_, queryRequest, mutationRequest, queryRequestWithHttpGet, withHeader, withTimeout
    , withCredentials, withQueryParams, withOperationName, send, sendWithTracker, toTask, mapError
    , discardParsedErrorData, withSimpleHttpError, parseableErrorAsSuccess, annotation_, make_, caseOf_, call_
    , values_
    )

{-|
# Generated bindings for Graphql.Http

@docs moduleName_, queryRequest, mutationRequest, queryRequestWithHttpGet, withHeader, withTimeout
@docs withCredentials, withQueryParams, withOperationName, send, sendWithTracker, toTask
@docs mapError, discardParsedErrorData, withSimpleHttpError, parseableErrorAsSuccess, annotation_, make_
@docs caseOf_, call_, values_
-}


import Elm
import Elm.Annotation as Type
import Elm.Arg
import Elm.Case


{-| The name of this module. -}
moduleName_ : List String
moduleName_ =
    [ "Graphql", "Http" ]


{-| Initialize a basic request from a Query. You can add on options with `withHeader`,
`withTimeout`, `withCredentials`, and send it with `Graphql.Http.send`.

queryRequest: 
    String
    -> Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootQuery
    -> Graphql.Http.Request decodesTo
-}
queryRequest : String -> Elm.Expression -> Elm.Expression
queryRequest queryRequestArg_ queryRequestArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "queryRequest"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootQuery"
                                    []
                              ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ Elm.string queryRequestArg_, queryRequestArg_0 ]


{-| Initialize a basic request from a Mutation. You can add on options with `withHeader`,
`withTimeout`, `withCredentials`, and send it with `Graphql.Http.send`.

mutationRequest: 
    String
    -> Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootMutation
    -> Graphql.Http.Request decodesTo
-}
mutationRequest : String -> Elm.Expression -> Elm.Expression
mutationRequest mutationRequestArg_ mutationRequestArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "mutationRequest"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootMutation"
                                    []
                              ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ Elm.string mutationRequestArg_, mutationRequestArg_0 ]


{-| Exactly like `queryRequest`, but with an option to use the HTTP GET request
method. You will probably want to use `GetIfShortEnough`, which uses GET if the
full URL ends up being under 2000 characters, or POST otherwise, since [some browsers
don't support URLs over a certain length](https://stackoverflow.com/questions/812925/what-is-the-maximum-possible-length-of-a-query-string?noredirect=1&lq=1).
`GetIfShortEnough` will typically do what you need. If you must use GET no matter
what when hitting your endpoint, you can use `AlwaysGet`.

`queryRequest` always uses POST since some GraphQL API's don't support GET
requests (for example, the Github API assumes that you are doing an introspection
query if you make a GET request). But for semantic reasons, GET requests
are sometimes useful for sending GraphQL Query requests. That is, a GraphQL Query
does not perform side-effects on the server like a Mutation does, so a GET
indicates this and allows some servers to cache requests. See
[this github thread from the Apollo project](https://github.com/apollographql/apollo-client/issues/813)
for more details.

queryRequestWithHttpGet: 
    String
    -> Graphql.Http.QueryRequestMethod
    -> Graphql.SelectionSet.SelectionSet decodesTo Graphql.Operation.RootQuery
    -> Graphql.Http.Request decodesTo
-}
queryRequestWithHttpGet :
    String -> Elm.Expression -> Elm.Expression -> Elm.Expression
queryRequestWithHttpGet queryRequestWithHttpGetArg_ queryRequestWithHttpGetArg_0 queryRequestWithHttpGetArg_1 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "queryRequestWithHttpGet"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "QueryRequestMethod"
                              []
                          , Type.namedWith
                              [ "Graphql", "SelectionSet" ]
                              "SelectionSet"
                              [ Type.var "decodesTo"
                              , Type.namedWith
                                    [ "Graphql", "Operation" ]
                                    "RootQuery"
                                    []
                              ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ Elm.string queryRequestWithHttpGetArg_
        , queryRequestWithHttpGetArg_0
        , queryRequestWithHttpGetArg_1
        ]


{-| Add a header.

    makeRequest : Cmd Msg
    makeRequest =
        query
            |> Graphql.Http.queryRequest "https://api.github.com/graphql"
            |> Graphql.Http.withHeader "authorization" "Bearer <my token>"
            |> Graphql.Http.send (RemoteData.fromResult >> GotResponse)

withHeader: 
    String
    -> String
    -> Graphql.Http.Request decodesTo
    -> Graphql.Http.Request decodesTo
-}
withHeader : String -> String -> Elm.Expression -> Elm.Expression
withHeader withHeaderArg_ withHeaderArg_0 withHeaderArg_1 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "withHeader"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.string
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ Elm.string withHeaderArg_
        , Elm.string withHeaderArg_0
        , withHeaderArg_1
        ]


{-| Add a timeout.

withTimeout: Float -> Graphql.Http.Request decodesTo -> Graphql.Http.Request decodesTo
-}
withTimeout : Float -> Elm.Expression -> Elm.Expression
withTimeout withTimeoutArg_ withTimeoutArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "withTimeout"
             , annotation =
                 Just
                     (Type.function
                          [ Type.float
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ Elm.float withTimeoutArg_, withTimeoutArg_0 ]


{-| Set with credentials to true. See [the `XMLHttpRequest/withCredentials` docs](https://developer.mozilla.org/en-US/docs/Web/API/XMLHttpRequest/withCredentials)
to understand exactly what happens.

Under the hood, this will use either [`Http.riskyRequest`](https://package.elm-lang.org/packages/elm/http/latest/Http#riskyRequest)
or [`Http.riskyTask`](https://package.elm-lang.org/packages/elm/http/latest/Http#riskyTask).

withCredentials: Graphql.Http.Request decodesTo -> Graphql.Http.Request decodesTo
-}
withCredentials : Elm.Expression -> Elm.Expression
withCredentials withCredentialsArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "withCredentials"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ withCredentialsArg_ ]


{-| Add query params. The values will be Uri encoded.

    makeRequest : Cmd Msg
    makeRequest =
        query
            |> Graphql.Http.queryRequest "https://api.github.com/graphql"
            |> Graphql.Http.withQueryParams [ ( "version", "1.2.3" ) ]
            |> Graphql.Http.send (RemoteData.fromResult >> GotResponse)

withQueryParams: 
    List ( String, String )
    -> Graphql.Http.Request decodesTo
    -> Graphql.Http.Request decodesTo
-}
withQueryParams : List Elm.Expression -> Elm.Expression -> Elm.Expression
withQueryParams withQueryParamsArg_ withQueryParamsArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "withQueryParams"
             , annotation =
                 Just
                     (Type.function
                          [ Type.list (Type.tuple Type.string Type.string)
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ Elm.list withQueryParamsArg_, withQueryParamsArg_0 ]


{-| Set an operation name. This is a meaningful and explicit name for your operation,
very helpful for debugging and server-side logging.
See <https://graphql.org/learn/queries/#operation-name>

    makeRequest : Cmd Msg
    makeRequest =
        query
            |> Graphql.Http.queryRequest "https://api.github.com/graphql"
            |> Graphql.Http.withOperationName "HeroNameAndFriends"
            |> Graphql.Http.send (RemoteData.fromResult >> GotResponse)

withOperationName: String -> Graphql.Http.Request decodesTo -> Graphql.Http.Request decodesTo
-}
withOperationName : String -> Elm.Expression -> Elm.Expression
withOperationName withOperationNameArg_ withOperationNameArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "withOperationName"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Request"
                               [ Type.var "decodesTo" ]
                          )
                     )
             }
        )
        [ Elm.string withOperationNameArg_, withOperationNameArg_0 ]


{-| Send the `Graphql.Request`
You can use it on its own, or with a library like
[RemoteData](http://package.elm-lang.org/packages/krisajenkins/remotedata/latest/).

    import Graphql.Http
    import Graphql.OptionalArgument exposing (OptionalArgument(..))
    import RemoteData exposing (RemoteData)

    type Msg
        = GotResponse RemoteData (Graphql.Http.Error Response) Response

    makeRequest : Cmd Msg
    makeRequest =
        query
            |> Graphql.Http.queryRequest "https://elm-graphql.onrender.com/"
            |> Graphql.Http.withHeader "authorization" "Bearer abcdefgh12345678"
            -- If you're not using remote data, it's just
            -- |> Graphql.Http.send GotResponse
            -- With remote data, it's as below
            |> Graphql.Http.send (RemoteData.fromResult >> GotResponse)

If any errors are present, you will get a `GraphqlError` that includes the details.
GraphQL allows for partial data to be returned in the case of errors so you can
inspect the data returned in the `GraphqlError` if you would like to try to recover
any data that made it through in the response.

send: 
    (Result.Result (Graphql.Http.Error decodesTo) decodesTo -> msg)
    -> Graphql.Http.Request decodesTo
    -> Platform.Cmd.Cmd msg
-}
send : (Elm.Expression -> Elm.Expression) -> Elm.Expression -> Elm.Expression
send sendArg_ sendArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "send"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function
                              [ Type.namedWith
                                    [ "Result" ]
                                    "Result"
                                    [ Type.namedWith
                                        [ "Graphql", "Http" ]
                                        "Error"
                                        [ Type.var "decodesTo" ]
                                    , Type.var "decodesTo"
                                    ]
                              ]
                              (Type.var "msg")
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith [] "Cmd" [ Type.var "msg" ])
                     )
             }
        )
        [ Elm.functionReduced "sendUnpack" sendArg_, sendArg_0 ]


{-| Exactly like `Graphql.Http.send` except it allows you to use the `String`
passed in as the tracker to [`track`](https://package.elm-lang.org/packages/elm/http/2.0.0/Http#track)
and [`cancel`](https://package.elm-lang.org/packages/elm/http/2.0.0/Http#cancel)
requests using the core Elm `Http` package (see
[the `Http.request` docs](https://package.elm-lang.org/packages/elm/http/2.0.0/Http#request))

sendWithTracker: 
    String
    -> (Result.Result (Graphql.Http.Error decodesTo) decodesTo -> msg)
    -> Graphql.Http.Request decodesTo
    -> Platform.Cmd.Cmd msg
-}
sendWithTracker :
    String
    -> (Elm.Expression -> Elm.Expression)
    -> Elm.Expression
    -> Elm.Expression
sendWithTracker sendWithTrackerArg_ sendWithTrackerArg_0 sendWithTrackerArg_1 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "sendWithTracker"
             , annotation =
                 Just
                     (Type.function
                          [ Type.string
                          , Type.function
                              [ Type.namedWith
                                    [ "Result" ]
                                    "Result"
                                    [ Type.namedWith
                                        [ "Graphql", "Http" ]
                                        "Error"
                                        [ Type.var "decodesTo" ]
                                    , Type.var "decodesTo"
                                    ]
                              ]
                              (Type.var "msg")
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith [] "Cmd" [ Type.var "msg" ])
                     )
             }
        )
        [ Elm.string sendWithTrackerArg_
        , Elm.functionReduced "sendWithTrackerUnpack" sendWithTrackerArg_0
        , sendWithTrackerArg_1
        ]


{-| Convert a Request to a Task. See `Graphql.Http.send` for an example of
how to build up a Request.

toTask: 
    Graphql.Http.Request decodesTo
    -> Task.Task (Graphql.Http.Error decodesTo) decodesTo
-}
toTask : Elm.Expression -> Elm.Expression
toTask toTaskArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "toTask"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                          ]
                          (Type.namedWith
                               [ "Task" ]
                               "Task"
                               [ Type.namedWith
                                   [ "Graphql", "Http" ]
                                   "Error"
                                   [ Type.var "decodesTo" ]
                               , Type.var "decodesTo"
                               ]
                          )
                     )
             }
        )
        [ toTaskArg_ ]


{-| Map the error data if it is `ParsedData`.

mapError: (a -> b) -> Graphql.Http.Error a -> Graphql.Http.Error b
-}
mapError :
    (Elm.Expression -> Elm.Expression) -> Elm.Expression -> Elm.Expression
mapError mapErrorArg_ mapErrorArg_0 =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "mapError"
             , annotation =
                 Just
                     (Type.function
                          [ Type.function [ Type.var "a" ] (Type.var "b")
                          , Type.namedWith
                              [ "Graphql", "Http" ]
                              "Error"
                              [ Type.var "a" ]
                          ]
                          (Type.namedWith
                               [ "Graphql", "Http" ]
                               "Error"
                               [ Type.var "b" ]
                          )
                     )
             }
        )
        [ Elm.functionReduced "mapErrorUnpack" mapErrorArg_, mapErrorArg_0 ]


{-| Useful when you don't want to deal with the recovered data if there is `ParsedData`.
Just a shorthand for `mapError` that will turn any `ParsedData` into `()`.

This is helpful if you want to simplify your types, or if you are combining multiple
results together and you need the error types to line up (but you don't care about
recovering parsed data when there are GraphQL errors in the response).

In the examples below, notice the error type is now `(Graphql.Http.Error ())`.

You can use this when you call `Graphql.Http.send` like so:

    import Graphql.Http

    type Msg
        = GotResponse (Result (Graphql.Http.Error ()) Response)

    makeRequest =
        query
            |> Graphql.Http.queryRequest "http://elm-graphql.herokuapp.com"
            |> Graphql.Http.send
                (Graphql.Http.discardParsedErrorData
                    >> RemoteData.fromResult
                    >> GotResponse
                )

Or if you are using the RemoteData package:

    import Graphql.Http
    import RemoteData exposing (RemoteData)

    type Msg
        = GotResponse (RemoteData (Graphql.Http.Error ()) Response)

    makeRequest =
        query
            |> Graphql.Http.queryRequest "http://elm-graphql.herokuapp.com"
            |> Graphql.Http.send
                (Graphql.Http.discardParsedErrorData
                    >> RemoteData.fromResult
                    >> GotResponse
                )

discardParsedErrorData: 
    Result.Result (Graphql.Http.Error decodesTo) decodesTo
    -> Result.Result (Graphql.Http.Error a) decodesTo
-}
discardParsedErrorData : Elm.Expression -> Elm.Expression
discardParsedErrorData discardParsedErrorDataArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "discardParsedErrorData"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Result" ]
                              "Result"
                              [ Type.namedWith
                                    [ "Graphql", "Http" ]
                                    "Error"
                                    [ Type.var "decodesTo" ]
                              , Type.var "decodesTo"
                              ]
                          ]
                          (Type.namedWith
                               [ "Result" ]
                               "Result"
                               [ Type.namedWith
                                   [ "Graphql", "Http" ]
                                   "Error"
                                   [ Type.var "a" ]
                               , Type.var "decodesTo"
                               ]
                          )
                     )
             }
        )
        [ discardParsedErrorDataArg_ ]


{-| Useful when you want to combine together an Http response with a Graphql
request response.

    -- this is just the type that our query decodes to
    type alias Response =
        { hello : String }

    type Msg
        = GotResponse (RemoteData (Graphql.Http.RawError Response Http.Error) Response)

    request =
        query
            |> Graphql.Http.queryRequest "https://some-graphql-api.com"
            |> Graphql.Http.send
                (Graphql.Http.withSimpleHttpError
                    >> RemoteData.fromResult
                    >> GotResponse
                )

    combinedResponses =
        RemoteData.map2 Tuple.pair
            model.graphqlResponse
            (model.plainHttpResponse |> RemoteData.mapError Graphql.Http.HttpError)

withSimpleHttpError: 
    Result.Result (Graphql.Http.Error parsedData) decodesTo
    -> Result.Result (Graphql.Http.RawError parsedData Http.Error) decodesTo
-}
withSimpleHttpError : Elm.Expression -> Elm.Expression
withSimpleHttpError withSimpleHttpErrorArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "withSimpleHttpError"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Result" ]
                              "Result"
                              [ Type.namedWith
                                    [ "Graphql", "Http" ]
                                    "Error"
                                    [ Type.var "parsedData" ]
                              , Type.var "decodesTo"
                              ]
                          ]
                          (Type.namedWith
                               [ "Result" ]
                               "Result"
                               [ Type.namedWith
                                   [ "Graphql", "Http" ]
                                   "RawError"
                                   [ Type.var "parsedData"
                                   , Type.namedWith [ "Http" ] "Error" []
                                   ]
                               , Type.var "decodesTo"
                               ]
                          )
                     )
             }
        )
        [ withSimpleHttpErrorArg_ ]


{-| WARNING: When using this function you lose information. Make sure this is
the approach you want before using this.

Treat responses with GraphQL errors as successful responses if the data can
be parsed. If you want to use the successfully decoded data without ignoring the
GraphQL error you can do a pattern match on the `Graphql.Http.Error` type
(it contains `PossiblyParsedData` which is either unparsed with a raw
`Json.Decode.Value` or else it contains successfully decoded data).

parseableErrorAsSuccess: 
    Result.Result (Graphql.Http.Error decodesTo) decodesTo
    -> Result.Result (Graphql.Http.Error ()) decodesTo
-}
parseableErrorAsSuccess : Elm.Expression -> Elm.Expression
parseableErrorAsSuccess parseableErrorAsSuccessArg_ =
    Elm.apply
        (Elm.value
             { importFrom = [ "Graphql", "Http" ]
             , name = "parseableErrorAsSuccess"
             , annotation =
                 Just
                     (Type.function
                          [ Type.namedWith
                              [ "Result" ]
                              "Result"
                              [ Type.namedWith
                                    [ "Graphql", "Http" ]
                                    "Error"
                                    [ Type.var "decodesTo" ]
                              , Type.var "decodesTo"
                              ]
                          ]
                          (Type.namedWith
                               [ "Result" ]
                               "Result"
                               [ Type.namedWith
                                   [ "Graphql", "Http" ]
                                   "Error"
                                   [ Type.unit ]
                               , Type.var "decodesTo"
                               ]
                          )
                     )
             }
        )
        [ parseableErrorAsSuccessArg_ ]


annotation_ :
    { request : Type.Annotation -> Type.Annotation
    , httpError : Type.Annotation
    , error : Type.Annotation -> Type.Annotation
    , rawError : Type.Annotation -> Type.Annotation -> Type.Annotation
    , queryRequestMethod : Type.Annotation
    }
annotation_ =
    { request =
        \requestArg0 ->
            Type.namedWith [ "Graphql", "Http" ] "Request" [ requestArg0 ]
    , httpError = Type.namedWith [ "Graphql", "Http" ] "HttpError" []
    , error =
        \errorArg0 ->
            Type.alias
                moduleName_
                "Error"
                [ errorArg0 ]
                (Type.namedWith
                     [ "Graphql", "Http" ]
                     "RawError"
                     [ Type.var "parsedData"
                     , Type.namedWith [ "Graphql", "Http" ] "HttpError" []
                     ]
                )
    , rawError =
        \rawErrorArg0 rawErrorArg1 ->
            Type.namedWith
                [ "Graphql", "Http" ]
                "RawError"
                [ rawErrorArg0, rawErrorArg1 ]
    , queryRequestMethod =
        Type.namedWith [ "Graphql", "Http" ] "QueryRequestMethod" []
    }


make_ :
    { badUrl : Elm.Expression -> Elm.Expression
    , timeout : Elm.Expression
    , networkError : Elm.Expression
    , badStatus : Elm.Expression -> Elm.Expression -> Elm.Expression
    , badPayload : Elm.Expression -> Elm.Expression
    , graphqlError : Elm.Expression -> Elm.Expression -> Elm.Expression
    , httpError : Elm.Expression -> Elm.Expression
    , alwaysGet : Elm.Expression
    , getIfShortEnough : Elm.Expression
    }
make_ =
    { badUrl =
        \ar0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "BadUrl"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "HttpError"
                                  []
                             )
                     }
                )
                [ ar0 ]
    , timeout =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "Timeout"
            , annotation =
                Just (Type.namedWith [ "Graphql", "Http" ] "HttpError" [])
            }
    , networkError =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "NetworkError"
            , annotation =
                Just (Type.namedWith [ "Graphql", "Http" ] "HttpError" [])
            }
    , badStatus =
        \ar0 ar1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "BadStatus"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "HttpError"
                                  []
                             )
                     }
                )
                [ ar0, ar1 ]
    , badPayload =
        \ar0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "BadPayload"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "HttpError"
                                  []
                             )
                     }
                )
                [ ar0 ]
    , graphqlError =
        \ar0 ar1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "GraphqlError"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "RawError"
                                  [ Type.var "parsedData"
                                  , Type.var "httpError"
                                  ]
                             )
                     }
                )
                [ ar0, ar1 ]
    , httpError =
        \ar0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "HttpError"
                     , annotation =
                         Just
                             (Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "RawError"
                                  [ Type.var "parsedData"
                                  , Type.var "httpError"
                                  ]
                             )
                     }
                )
                [ ar0 ]
    , alwaysGet =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "AlwaysGet"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Graphql", "Http" ]
                         "QueryRequestMethod"
                         []
                    )
            }
    , getIfShortEnough =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "GetIfShortEnough"
            , annotation =
                Just
                    (Type.namedWith
                         [ "Graphql", "Http" ]
                         "QueryRequestMethod"
                         []
                    )
            }
    }


caseOf_ =
    { httpError =
        \httpErrorExpression httpErrorTags ->
            Elm.Case.custom
                httpErrorExpression
                (Type.namedWith [ "Graphql", "Http" ] "HttpError" [])
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "BadUrl"
                       httpErrorTags.badUrl |> Elm.Arg.item
                                                     (Elm.Arg.varWith
                                                            "arg_0"
                                                            Type.string
                                                     )
                    )
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType "Timeout" httpErrorTags.timeout)
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType
                       "NetworkError"
                       httpErrorTags.networkError
                    )
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType
                       "BadStatus"
                       httpErrorTags.badStatus |> Elm.Arg.item
                                                        (Elm.Arg.varWith
                                                               "httpMetadata"
                                                               (Type.namedWith
                                                                      [ "Http" ]
                                                                      "Metadata"
                                                                      []
                                                               )
                                                        ) |> Elm.Arg.item
                                                                   (Elm.Arg.varWith
                                                                          "arg_1"
                                                                          Type.string
                                                                   )
                    )
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType
                       "BadPayload"
                       httpErrorTags.badPayload |> Elm.Arg.item
                                                         (Elm.Arg.varWith
                                                                "jsonDecodeError"
                                                                (Type.namedWith
                                                                       [ "Json"
                                                                       , "Decode"
                                                                       ]
                                                                       "Error"
                                                                       []
                                                                )
                                                         )
                    )
                    Basics.identity
                ]
    , rawError =
        \rawErrorExpression rawErrorTags ->
            Elm.Case.custom
                rawErrorExpression
                (Type.namedWith
                     [ "Graphql", "Http" ]
                     "RawError"
                     [ Type.var "parsedData", Type.var "httpError" ]
                )
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "GraphqlError"
                       rawErrorTags.graphqlError |> Elm.Arg.item
                                                          (Elm.Arg.varWith
                                                                 "graphqlHttpGraphqlErrorPossiblyParsedData"
                                                                 (Type.namedWith
                                                                        [ "Graphql"
                                                                        , "Http"
                                                                        , "GraphqlError"
                                                                        ]
                                                                        "PossiblyParsedData"
                                                                        [ Type.var
                                                                              "parsedData"
                                                                        ]
                                                                 )
                                                          ) |> Elm.Arg.item
                                                                     (Elm.Arg.varWith
                                                                            "arg_1"
                                                                            (Type.list
                                                                                   (Type.namedWith
                                                                                          [ "Graphql"
                                                                                          , "Http"
                                                                                          , "GraphqlError"
                                                                                          ]
                                                                                          "GraphqlError"
                                                                                          []
                                                                                   )
                                                                            )
                                                                     )
                    )
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType
                       "HttpError"
                       rawErrorTags.httpError |> Elm.Arg.item
                                                       (Elm.Arg.varWith
                                                              "httpError"
                                                              (Type.var
                                                                     "httpError"
                                                              )
                                                       )
                    )
                    Basics.identity
                ]
    , queryRequestMethod =
        \queryRequestMethodExpression queryRequestMethodTags ->
            Elm.Case.custom
                queryRequestMethodExpression
                (Type.namedWith [ "Graphql", "Http" ] "QueryRequestMethod" [])
                [ Elm.Case.branch
                    (Elm.Arg.customType
                       "AlwaysGet"
                       queryRequestMethodTags.alwaysGet
                    )
                    Basics.identity
                , Elm.Case.branch
                    (Elm.Arg.customType
                       "GetIfShortEnough"
                       queryRequestMethodTags.getIfShortEnough
                    )
                    Basics.identity
                ]
    }


call_ :
    { queryRequest : Elm.Expression -> Elm.Expression -> Elm.Expression
    , mutationRequest : Elm.Expression -> Elm.Expression -> Elm.Expression
    , queryRequestWithHttpGet :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    , withHeader :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    , withTimeout : Elm.Expression -> Elm.Expression -> Elm.Expression
    , withCredentials : Elm.Expression -> Elm.Expression
    , withQueryParams : Elm.Expression -> Elm.Expression -> Elm.Expression
    , withOperationName : Elm.Expression -> Elm.Expression -> Elm.Expression
    , send : Elm.Expression -> Elm.Expression -> Elm.Expression
    , sendWithTracker :
        Elm.Expression -> Elm.Expression -> Elm.Expression -> Elm.Expression
    , toTask : Elm.Expression -> Elm.Expression
    , mapError : Elm.Expression -> Elm.Expression -> Elm.Expression
    , discardParsedErrorData : Elm.Expression -> Elm.Expression
    , withSimpleHttpError : Elm.Expression -> Elm.Expression
    , parseableErrorAsSuccess : Elm.Expression -> Elm.Expression
    }
call_ =
    { queryRequest =
        \queryRequestArg_ queryRequestArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "queryRequest"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootQuery"
                                            []
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ queryRequestArg_, queryRequestArg_0 ]
    , mutationRequest =
        \mutationRequestArg_ mutationRequestArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "mutationRequest"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootMutation"
                                            []
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ mutationRequestArg_, mutationRequestArg_0 ]
    , queryRequestWithHttpGet =
        \queryRequestWithHttpGetArg_ queryRequestWithHttpGetArg_0 queryRequestWithHttpGetArg_1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "queryRequestWithHttpGet"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "QueryRequestMethod"
                                      []
                                  , Type.namedWith
                                      [ "Graphql", "SelectionSet" ]
                                      "SelectionSet"
                                      [ Type.var "decodesTo"
                                      , Type.namedWith
                                            [ "Graphql", "Operation" ]
                                            "RootQuery"
                                            []
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ queryRequestWithHttpGetArg_
                , queryRequestWithHttpGetArg_0
                , queryRequestWithHttpGetArg_1
                ]
    , withHeader =
        \withHeaderArg_ withHeaderArg_0 withHeaderArg_1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "withHeader"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.string
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ withHeaderArg_, withHeaderArg_0, withHeaderArg_1 ]
    , withTimeout =
        \withTimeoutArg_ withTimeoutArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "withTimeout"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.float
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ withTimeoutArg_, withTimeoutArg_0 ]
    , withCredentials =
        \withCredentialsArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "withCredentials"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ withCredentialsArg_ ]
    , withQueryParams =
        \withQueryParamsArg_ withQueryParamsArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "withQueryParams"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.list
                                      (Type.tuple Type.string Type.string)
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ withQueryParamsArg_, withQueryParamsArg_0 ]
    , withOperationName =
        \withOperationNameArg_ withOperationNameArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "withOperationName"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Request"
                                       [ Type.var "decodesTo" ]
                                  )
                             )
                     }
                )
                [ withOperationNameArg_, withOperationNameArg_0 ]
    , send =
        \sendArg_ sendArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "send"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.namedWith
                                            [ "Result" ]
                                            "Result"
                                            [ Type.namedWith
                                                [ "Graphql", "Http" ]
                                                "Error"
                                                [ Type.var "decodesTo" ]
                                            , Type.var "decodesTo"
                                            ]
                                      ]
                                      (Type.var "msg")
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith [] "Cmd" [ Type.var "msg" ])
                             )
                     }
                )
                [ sendArg_, sendArg_0 ]
    , sendWithTracker =
        \sendWithTrackerArg_ sendWithTrackerArg_0 sendWithTrackerArg_1 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "sendWithTracker"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.string
                                  , Type.function
                                      [ Type.namedWith
                                            [ "Result" ]
                                            "Result"
                                            [ Type.namedWith
                                                [ "Graphql", "Http" ]
                                                "Error"
                                                [ Type.var "decodesTo" ]
                                            , Type.var "decodesTo"
                                            ]
                                      ]
                                      (Type.var "msg")
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith [] "Cmd" [ Type.var "msg" ])
                             )
                     }
                )
                [ sendWithTrackerArg_
                , sendWithTrackerArg_0
                , sendWithTrackerArg_1
                ]
    , toTask =
        \toTaskArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "toTask"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Request"
                                      [ Type.var "decodesTo" ]
                                  ]
                                  (Type.namedWith
                                       [ "Task" ]
                                       "Task"
                                       [ Type.namedWith
                                           [ "Graphql", "Http" ]
                                           "Error"
                                           [ Type.var "decodesTo" ]
                                       , Type.var "decodesTo"
                                       ]
                                  )
                             )
                     }
                )
                [ toTaskArg_ ]
    , mapError =
        \mapErrorArg_ mapErrorArg_0 ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "mapError"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.function
                                      [ Type.var "a" ]
                                      (Type.var "b")
                                  , Type.namedWith
                                      [ "Graphql", "Http" ]
                                      "Error"
                                      [ Type.var "a" ]
                                  ]
                                  (Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Error"
                                       [ Type.var "b" ]
                                  )
                             )
                     }
                )
                [ mapErrorArg_, mapErrorArg_0 ]
    , discardParsedErrorData =
        \discardParsedErrorDataArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "discardParsedErrorData"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Result" ]
                                      "Result"
                                      [ Type.namedWith
                                            [ "Graphql", "Http" ]
                                            "Error"
                                            [ Type.var "decodesTo" ]
                                      , Type.var "decodesTo"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Result" ]
                                       "Result"
                                       [ Type.namedWith
                                           [ "Graphql", "Http" ]
                                           "Error"
                                           [ Type.var "a" ]
                                       , Type.var "decodesTo"
                                       ]
                                  )
                             )
                     }
                )
                [ discardParsedErrorDataArg_ ]
    , withSimpleHttpError =
        \withSimpleHttpErrorArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "withSimpleHttpError"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Result" ]
                                      "Result"
                                      [ Type.namedWith
                                            [ "Graphql", "Http" ]
                                            "Error"
                                            [ Type.var "parsedData" ]
                                      , Type.var "decodesTo"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Result" ]
                                       "Result"
                                       [ Type.namedWith
                                           [ "Graphql", "Http" ]
                                           "RawError"
                                           [ Type.var "parsedData"
                                           , Type.namedWith
                                                 [ "Http" ]
                                                 "Error"
                                                 []
                                           ]
                                       , Type.var "decodesTo"
                                       ]
                                  )
                             )
                     }
                )
                [ withSimpleHttpErrorArg_ ]
    , parseableErrorAsSuccess =
        \parseableErrorAsSuccessArg_ ->
            Elm.apply
                (Elm.value
                     { importFrom = [ "Graphql", "Http" ]
                     , name = "parseableErrorAsSuccess"
                     , annotation =
                         Just
                             (Type.function
                                  [ Type.namedWith
                                      [ "Result" ]
                                      "Result"
                                      [ Type.namedWith
                                            [ "Graphql", "Http" ]
                                            "Error"
                                            [ Type.var "decodesTo" ]
                                      , Type.var "decodesTo"
                                      ]
                                  ]
                                  (Type.namedWith
                                       [ "Result" ]
                                       "Result"
                                       [ Type.namedWith
                                           [ "Graphql", "Http" ]
                                           "Error"
                                           [ Type.unit ]
                                       , Type.var "decodesTo"
                                       ]
                                  )
                             )
                     }
                )
                [ parseableErrorAsSuccessArg_ ]
    }


values_ :
    { queryRequest : Elm.Expression
    , mutationRequest : Elm.Expression
    , queryRequestWithHttpGet : Elm.Expression
    , withHeader : Elm.Expression
    , withTimeout : Elm.Expression
    , withCredentials : Elm.Expression
    , withQueryParams : Elm.Expression
    , withOperationName : Elm.Expression
    , send : Elm.Expression
    , sendWithTracker : Elm.Expression
    , toTask : Elm.Expression
    , mapError : Elm.Expression
    , discardParsedErrorData : Elm.Expression
    , withSimpleHttpError : Elm.Expression
    , parseableErrorAsSuccess : Elm.Expression
    }
values_ =
    { queryRequest =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "queryRequest"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootQuery"
                                   []
                             ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , mutationRequest =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "mutationRequest"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootMutation"
                                   []
                             ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , queryRequestWithHttpGet =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "queryRequestWithHttpGet"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "QueryRequestMethod"
                             []
                         , Type.namedWith
                             [ "Graphql", "SelectionSet" ]
                             "SelectionSet"
                             [ Type.var "decodesTo"
                             , Type.namedWith
                                   [ "Graphql", "Operation" ]
                                   "RootQuery"
                                   []
                             ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , withHeader =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "withHeader"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.string
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , withTimeout =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "withTimeout"
            , annotation =
                Just
                    (Type.function
                         [ Type.float
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , withCredentials =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "withCredentials"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , withQueryParams =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "withQueryParams"
            , annotation =
                Just
                    (Type.function
                         [ Type.list (Type.tuple Type.string Type.string)
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , withOperationName =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "withOperationName"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Request"
                              [ Type.var "decodesTo" ]
                         )
                    )
            }
    , send =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "send"
            , annotation =
                Just
                    (Type.function
                         [ Type.function
                             [ Type.namedWith
                                   [ "Result" ]
                                   "Result"
                                   [ Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Error"
                                       [ Type.var "decodesTo" ]
                                   , Type.var "decodesTo"
                                   ]
                             ]
                             (Type.var "msg")
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith [] "Cmd" [ Type.var "msg" ])
                    )
            }
    , sendWithTracker =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "sendWithTracker"
            , annotation =
                Just
                    (Type.function
                         [ Type.string
                         , Type.function
                             [ Type.namedWith
                                   [ "Result" ]
                                   "Result"
                                   [ Type.namedWith
                                       [ "Graphql", "Http" ]
                                       "Error"
                                       [ Type.var "decodesTo" ]
                                   , Type.var "decodesTo"
                                   ]
                             ]
                             (Type.var "msg")
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith [] "Cmd" [ Type.var "msg" ])
                    )
            }
    , toTask =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "toTask"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Graphql", "Http" ]
                             "Request"
                             [ Type.var "decodesTo" ]
                         ]
                         (Type.namedWith
                              [ "Task" ]
                              "Task"
                              [ Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "Error"
                                  [ Type.var "decodesTo" ]
                              , Type.var "decodesTo"
                              ]
                         )
                    )
            }
    , mapError =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "mapError"
            , annotation =
                Just
                    (Type.function
                         [ Type.function [ Type.var "a" ] (Type.var "b")
                         , Type.namedWith
                             [ "Graphql", "Http" ]
                             "Error"
                             [ Type.var "a" ]
                         ]
                         (Type.namedWith
                              [ "Graphql", "Http" ]
                              "Error"
                              [ Type.var "b" ]
                         )
                    )
            }
    , discardParsedErrorData =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "discardParsedErrorData"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Result" ]
                             "Result"
                             [ Type.namedWith
                                   [ "Graphql", "Http" ]
                                   "Error"
                                   [ Type.var "decodesTo" ]
                             , Type.var "decodesTo"
                             ]
                         ]
                         (Type.namedWith
                              [ "Result" ]
                              "Result"
                              [ Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "Error"
                                  [ Type.var "a" ]
                              , Type.var "decodesTo"
                              ]
                         )
                    )
            }
    , withSimpleHttpError =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "withSimpleHttpError"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Result" ]
                             "Result"
                             [ Type.namedWith
                                   [ "Graphql", "Http" ]
                                   "Error"
                                   [ Type.var "parsedData" ]
                             , Type.var "decodesTo"
                             ]
                         ]
                         (Type.namedWith
                              [ "Result" ]
                              "Result"
                              [ Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "RawError"
                                  [ Type.var "parsedData"
                                  , Type.namedWith [ "Http" ] "Error" []
                                  ]
                              , Type.var "decodesTo"
                              ]
                         )
                    )
            }
    , parseableErrorAsSuccess =
        Elm.value
            { importFrom = [ "Graphql", "Http" ]
            , name = "parseableErrorAsSuccess"
            , annotation =
                Just
                    (Type.function
                         [ Type.namedWith
                             [ "Result" ]
                             "Result"
                             [ Type.namedWith
                                   [ "Graphql", "Http" ]
                                   "Error"
                                   [ Type.var "decodesTo" ]
                             , Type.var "decodesTo"
                             ]
                         ]
                         (Type.namedWith
                              [ "Result" ]
                              "Result"
                              [ Type.namedWith
                                  [ "Graphql", "Http" ]
                                  "Error"
                                  [ Type.unit ]
                              , Type.var "decodesTo"
                              ]
                         )
                    )
            }
    }