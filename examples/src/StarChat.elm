port module StarChat exposing (main)

{-| A chat that receives its messages through a GraphQL subscription.

elm-graphql builds the documents and decodes the responses. Elm cannot open a
subscription by itself, so the JavaScript side does the transport: the program
sends the serialized documents through ports and gets the responses back the
same way. In this example the other side of the ports is a server simulated in
the browser (see `star-wars-server.ts`), which runs the documents against the
Star Wars schema. With a real server, the same ports would talk to a websocket
client instead.

-}

import Browser
import CustomScalarCodecs
import Graphql.Document
import Graphql.Operation exposing (RootMutation, RootSubscription)
import Graphql.SelectionSet as SelectionSet exposing (SelectionSet, with)
import Html exposing (Html, button, div, fieldset, h1, img, input, label, legend, li, p, text, ul)
import Html.Attributes exposing (alt, checked, class, disabled, name, src, type_)
import Html.Events exposing (onClick)
import Json.Decode
import Swapi.Enum.Phrase as Phrase exposing (Phrase)
import Swapi.Interface
import Swapi.Interface.Character
import Swapi.Mutation as Mutation
import Swapi.Object
import Swapi.Object.ChatMessage
import Swapi.Subscription as Subscription



-- PORTS


{-| Opens the subscription with the serialized document.
-}
port subscribe : String -> Cmd msg


{-| Sends a serialized mutation.
-}
port sendMutation : String -> Cmd msg


{-| Asks the simulated server to drop the connection, to see a reconnection.
-}
port dropConnection : () -> Cmd msg


{-| A response to the subscription: the JSON of one event.
-}
port gotSubscriptionData : (Json.Decode.Value -> msg) -> Sub msg


{-| The JSON response to a mutation.
-}
port gotMutationResponse : (Json.Decode.Value -> msg) -> Sub msg


{-| The new state of the connection: "connected" or "reconnecting".
-}
port connectionChanged : (String -> msg) -> Sub msg



-- GRAPHQL


type alias ChatMessage =
    { phrase : Phrase
    , character : Maybe Character
    }


type alias Character =
    { name : String
    , avatarUrl : String
    }


subscriptionDocument : SelectionSet ChatMessage RootSubscription
subscriptionDocument =
    Subscription.newMessage chatMessageSelection


chatMessageSelection : SelectionSet ChatMessage Swapi.Object.ChatMessage
chatMessageSelection =
    SelectionSet.succeed ChatMessage
        |> with Swapi.Object.ChatMessage.phrase
        |> with (Swapi.Object.ChatMessage.character characterSelection)


characterSelection : SelectionSet Character Swapi.Interface.Character
characterSelection =
    SelectionSet.succeed Character
        |> with Swapi.Interface.Character.name
        |> with Swapi.Interface.Character.avatarUrl


sendMessage : CustomScalarCodecs.Id -> Phrase -> SelectionSet (Maybe ()) RootMutation
sendMessage characterId phrase =
    Mutation.sendMessage { characterId = characterId, phrase = phrase } SelectionSet.empty



-- MODEL


type Connection
    = Connecting
    | Connected
    | Reconnecting


type alias Model =
    { messages : List ChatMessage
    , characterId : CustomScalarCodecs.Id
    , connection : Connection
    , problem : Maybe String
    }


init : () -> ( Model, Cmd Msg )
init () =
    ( { messages = []
      , characterId = CustomScalarCodecs.Id 1000
      , connection = Connecting
      , problem = Nothing
      }
    , subscribe (Graphql.Document.serializeSubscription subscriptionDocument)
    )



-- UPDATE


type Msg
    = ChangeCharacter CustomScalarCodecs.Id
    | SendMessage Phrase
    | DropConnection
    | GotSubscriptionData Json.Decode.Value
    | GotMutationResponse Json.Decode.Value
    | ConnectionChanged String


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        ChangeCharacter characterId ->
            ( { model | characterId = characterId }, Cmd.none )

        SendMessage phrase ->
            ( model, sendMutation (Graphql.Document.serializeMutation (sendMessage model.characterId phrase)) )

        DropConnection ->
            ( model, dropConnection () )

        GotSubscriptionData value ->
            case Json.Decode.decodeValue (Graphql.Document.decoder subscriptionDocument) value of
                Ok message ->
                    ( { model | messages = message :: model.messages, problem = Nothing }, Cmd.none )

                Err error ->
                    ( { model | problem = Just (Json.Decode.errorToString error) }, Cmd.none )

        GotMutationResponse value ->
            case Json.Decode.decodeValue (Graphql.Document.decoder (sendMessage model.characterId Phrase.Try)) value of
                Ok _ ->
                    ( model, Cmd.none )

                Err error ->
                    ( { model | problem = Just (Json.Decode.errorToString error) }, Cmd.none )

        ConnectionChanged "connected" ->
            ( { model | connection = Connected }, Cmd.none )

        ConnectionChanged _ ->
            ( { model | connection = Reconnecting }, Cmd.none )


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.batch
        [ gotSubscriptionData GotSubscriptionData
        , gotMutationResponse GotMutationResponse
        , connectionChanged ConnectionChanged
        ]



-- VIEW


characters : List ( CustomScalarCodecs.Id, String )
characters =
    [ ( CustomScalarCodecs.Id 1000, "Luke" )
    , ( CustomScalarCodecs.Id 1001, "Vader" )
    , ( CustomScalarCodecs.Id 1002, "Han" )
    , ( CustomScalarCodecs.Id 1003, "Leia" )
    , ( CustomScalarCodecs.Id 1004, "Tarkin" )
    , ( CustomScalarCodecs.Id 2000, "Threepio" )
    , ( CustomScalarCodecs.Id 2001, "Artoo" )
    ]


view : Model -> Html Msg
view model =
    let
        isConnected : Bool
        isConnected =
            model.connection == Connected
    in
    div [ class "star-chat" ]
        [ h1 [] [ text "Star Chat" ]
        , p [ class "note" ]
            [ text "The messages arrive through a GraphQL subscription. The server is simulated in the browser: it runs the documents that elm-graphql serializes against the Star Wars schema, and other characters chat too." ]
        , p [ class "status" ]
            [ text (connectionText model.connection)
            , button [ onClick DropConnection, disabled (not isConnected) ] [ text "Drop the connection" ]
            ]
        , fieldset []
            (legend [] [ text "Speak as" ] :: List.map (characterRadioButton model.characterId) characters)
        , div [ class "phrases" ]
            (List.map (\phrase -> button [ onClick (SendMessage phrase), disabled (not isConnected) ] [ text (phraseToString phrase) ]) Phrase.list)
        , case model.problem of
            Just problem ->
                p [ class "problem" ] [ text problem ]

            Nothing ->
                text ""
        , ul [ class "messages" ] (List.map messageView model.messages)
        ]


connectionText : Connection -> String
connectionText connection =
    case connection of
        Connecting ->
            "Connecting..."

        Connected ->
            "Connected."

        Reconnecting ->
            "Connection lost. Reconnecting..."


characterRadioButton : CustomScalarCodecs.Id -> ( CustomScalarCodecs.Id, String ) -> Html Msg
characterRadioButton selected ( characterId, characterName ) =
    label []
        [ input
            [ type_ "radio"
            , name "character"
            , checked (characterId == selected)
            , onClick (ChangeCharacter characterId)
            ]
            []
        , text characterName
        ]


messageView : ChatMessage -> Html msg
messageView message =
    case message.character of
        Just character ->
            li []
                [ img [ src character.avatarUrl, alt "" ] []
                , text (character.name ++ ": " ++ phraseToString message.phrase)
                ]

        Nothing ->
            li [] [ text (phraseToString message.phrase) ]


phraseToString : Phrase -> String
phraseToString phrase =
    case phrase of
        Phrase.Faith ->
            "I find your lack of faith disturbing."

        Phrase.Father ->
            "I am your father."

        Phrase.Help ->
            "Help me, Obi-Wan Kenobi. You're my only hope."

        Phrase.TheForce ->
            "May the Force be with you."

        Phrase.Try ->
            "Do, or do not, there is no try."

        Phrase.BadFeeling ->
            "I've got a bad feeling about this."

        Phrase.Droids ->
            "These aren't the droids you're looking for."

        Phrase.Traitor ->
            "You are a part of the Rebel Alliance and a traitor!"

        Phrase.Trap ->
            "It's a trap!"



-- MAIN


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , update = update
        , subscriptions = subscriptions
        , view = view
        }
