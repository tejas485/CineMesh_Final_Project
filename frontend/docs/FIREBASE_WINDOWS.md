# Firebase Setup for CineMesh (Windows / Flutter)

This document records the Firebase setup used while developing CineMesh on Windows. Firebase configuration is project-specific; use your own Firebase project and never copy another developer's private credentials.

## 1. What CineMesh uses

The Flutter frontend includes Firebase-based email authentication and related app integration. Firebase is initialized by the Flutter app using FlutterFire configuration.

> **Important:** Firebase client configuration files contain project/app identifiers and are not equivalent to server service-account private keys. However, they are still project-specific. Do not commit service-account JSON files, private keys, passwords, or other server credentials.

## 2. Configure Firebase for Flutter

Open PowerShell and go to the Flutter project:

```powershell
cd D:\github\CineMesh_Final_Project\frontend
```

Install/sign in to the Firebase CLI if not already done:

```powershell
npm install -g firebase-tools
firebase login
```

Install FlutterFire CLI:

```powershell
dart pub global activate flutterfire_cli
```

If `flutterfire` is not recognized, add Dart's pub-cache `bin` directory to your PATH or invoke it using the Dart pub global executable instructions for your installed Dart version.

Configure the app against your own Firebase project:

```powershell
flutterfire configure
```

Select the Firebase project and the platforms you intend to build. The command generates or updates:

```text
frontend/lib/firebase_options.dart
```

Then install dependencies and check the app:

```powershell
flutter pub get
flutter analyze
```

Firebase initialization should happen before `runApp()` in `main.dart`, using `DefaultFirebaseOptions.currentPlatform`. Refer to the official Flutter setup guide for current instructions.

## 3. Firebase Console checklist

In the Firebase Console:

1. Create or select a Firebase project.
2. Register the Android app using the Android application ID from the Flutter project.
3. Register other platforms only if you plan to run them.
4. Enable **Email/Password** under Authentication → Sign-in method if the app uses email/password sign-in.
5. Configure Firestore or other Firebase products only if the code uses them.
6. Review Firestore rules and Authentication settings before sharing a public demo.

Use the Firebase Console configuration generated for your own project. Don't use someone else's `google-services.json` or `firebase_options.dart`.

## 4. Windows desktop Firebase SDK note

FlutterFire packages are the Flutter Firebase integration. Separately, the local Windows build environment in this project was tested with the Firebase C++ SDK archive/version **12.7.0**, extracted outside the Git repository at:

```text
D:\FirebaseCppSDK
```

The archive was approximately 963 MB. The extracted folder name may vary, so inspect the directory and locate the SDK's `CMakeLists.txt` rather than assuming an exact nested path.

During local troubleshooting, the SDK's top-level CMake minimum-version declaration was adjusted to:

```cmake
cmake_minimum_required(VERSION 3.5)
```

This was a local compatibility workaround, not a CineMesh source-code change or a general Firebase recommendation. Keep the original downloaded archive; if the SDK folder is recreated, the local patch may need to be reapplied. Do not commit the SDK archive or extracted SDK folder.

Official Firebase C++ setup describes desktop support as beta/development-oriented. It is not a guarantee that every Firebase feature works in a Windows desktop Flutter build. FlutterFire's platform support and the C++ SDK's desktop support are separate topics.

## 5. Keep credentials and generated files safe

- Do not commit service-account JSON files, private keys, `.env` files, or production credentials.
- Keep local SDK archives and extracted SDK directories outside this repository.
- Use `.gitignore` for local generated files and secrets.
- Before committing, inspect staged files:

```powershell
git status
git diff --cached --name-only
```

Review any file containing credentials or local environment details before pushing.

## Official references

- [Firebase setup for Flutter](https://firebase.google.com/docs/flutter/setup)
- [Firebase C++ SDK setup](https://firebase.google.com/docs/cpp/setup)
- [FlutterFire / Firebase overview for Flutter](https://docs.flutter.dev/data-and-backend/firebase)
