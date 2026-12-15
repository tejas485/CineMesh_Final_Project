# CineMesh Flutter Frontend

CineMesh is a Flutter movie-discovery and recommendation chat prototype. The frontend provides the user-facing chat experience and connects to the local API gateway for recommendation requests. Firebase is used for the app's authentication/integration features.

## Prerequisites

- Flutter SDK and Dart
- Android Studio / Android SDK for Android builds
- Visual Studio with the Desktop development with C++ workload for Windows desktop builds
- Firebase project credentials/configuration for Firebase-enabled features
- Local CineMesh backend and gateway for recommendation requests

## Install dependencies

```powershell
cd D:\github\CineMesh_Final_Project\frontend
flutter pub get
flutter analyze
```

## Run on Windows desktop

Start the backend and gateway first (see their folder READMEs), then run:

```powershell
flutter run -d windows --dart-define=CINE_MESH_GATEWAY_URL=http://127.0.0.1:5000 --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

## Run on a physical Android device

A phone cannot use your PC's `127.0.0.1` address to reach services on the PC. For local testing, expose the gateway through ngrok and pass its current HTTPS URL:

```powershell
flutter run -d android --dart-define=CINE_MESH_GATEWAY_URL=https://YOUR-CURRENT-NGROK-URL --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

Replace the placeholder with the forwarding URL from your active ngrok session. The demo API key shown here is not a production secret.

## Firebase setup

Configure Firebase for your own project using FlutterFire CLI. Detailed steps, the Windows SDK note, and security guidance are in [docs/FIREBASE_WINDOWS.md](docs/FIREBASE_WINDOWS.md).

## ngrok Android testing

For starting the backend/gateway, installing ngrok, using the current tunnel URL, and troubleshooting Android connectivity, see [docs/NGROK_ANDROID.md](docs/NGROK_ANDROID.md).

## Source structure

See [`lib/README.md`](lib/README.md) for the Dart application structure and frontend implementation notes.

## Notes

- This is a prototype/demo setup, not a production deployment guide.
- The Windows Firebase C++ SDK is a separate native SDK; FlutterFire is the Firebase integration used by the Flutter application. The C++ SDK's desktop support is beta and development-oriented.
- Keep private credentials, service-account files, ngrok authtokens, and local SDK archives out of the repository.
