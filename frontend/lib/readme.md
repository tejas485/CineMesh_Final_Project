# CineMesh Flutter `lib/` — Technical Overview

This folder contains the Dart application source. The UI is organized by feature, reusable widgets, service/API logic, and data models.

## Current source layout

```text
lib/
├── main.dart
├── features/
│   ├── screens/
│   │   └── movie_chat_screen.dart
│   ├── services/
│   │   └── recommendation_service.dart
│   └── widgets/
│       ├── chat_bubble_widget.dart
│       ├── message_input_bar_widget.dart
│       └── movie_carousel_widget.dart
└── models/
    └── movie_model.dart
```

Check the actual repository tree if files have been added or renamed since this documentation was written.

## Architecture

```text
main.dart
  └── app initialization, Firebase setup, root navigation / authentication flow
        └── movie_chat_screen.dart
              ├── message_input_bar_widget.dart
              ├── chat_bubble_widget.dart
              ├── movie_carousel_widget.dart
              └── recommendation_service.dart
                    └── HTTP request to configured gateway
                          └── backend recommendation API
```

## Main components

### `main.dart`

Application entry point. It initializes the Flutter app and Firebase services/configuration used by the client, then builds the top-level app flow. Firebase initialization and authentication behavior should be verified against the current code before making platform-specific assumptions.

### `features/screens/movie_chat_screen.dart`

The primary conversation screen. It coordinates user input, conversation history/state, recommendation requests, and presentation of returned movie suggestions.

### `features/services/recommendation_service.dart`

Network/service layer for sending recommendation requests to the gateway. The gateway URL and demo API key are supplied at launch through Dart compile-time environment values:

- `CINE_MESH_GATEWAY_URL`
- `CINE_MESH_API_KEY`

This separation allows the app to use localhost on Windows and an HTTPS tunnel URL on a mobile device without editing Dart source.

### `features/widgets/chat_bubble_widget.dart`

Reusable UI for rendering chat messages, with visual distinction between user and assistant/system messages as implemented in the widget.

### `features/widgets/message_input_bar_widget.dart`

Reusable input and send controls for composing user prompts.

### `features/widgets/movie_carousel_widget.dart`

Reusable presentation for movie recommendation results, such as a horizontally browsable set of movie cards. Confirm the fields and interactions in the widget source.

### `models/movie_model.dart`

Movie data model used to parse and represent recommendation API responses. Keep JSON field names aligned with the backend/gateway response schema.

## Data flow

1. User enters a natural-language prompt in the chat screen.
2. The screen passes the prompt and relevant conversation history to the recommendation service.
3. The service sends an HTTP request to the configured gateway.
4. Gateway forwards the request to the backend recommendation endpoint.
5. The returned JSON is parsed into movie model objects.
6. The screen updates the conversation and renders results using reusable chat and carousel widgets.

## Firebase

The app includes Firebase-based email authentication and Firestore-related integration in the current project. Firebase is used for client identity/data features; the movie recommendation request itself travels through the gateway/backend path.

For Firebase setup, see [`../README.md`](../README.md). Never place server-side service-account credentials in Flutter source or compile-time defines.

## Code quality commands

Run from `frontend/`:

```powershell
flutter analyze
flutter test
```

`flutter test` runs the tests present in the project; it may report that no tests are currently defined.

## Extension ideas

- Add typed request/response models and explicit API error states.
- Add unit/widget tests for model parsing, service behavior, and chat UI.
- Add pagination or recommendation explanation fields if supported by the backend.
- Add robust loading, retry, offline, and timeout behavior.
- Keep authentication, recommendation API calls, and presentation responsibilities separated.
