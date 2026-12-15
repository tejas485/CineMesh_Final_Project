# CineMesh — AI Movie Recommendation Prototype

CineMesh is a Flutter-based movie discovery and recommendation prototype with a chat-style interface. It demonstrates a frontend-to-gateway-to-recommendation-backend flow, Firebase-enabled authentication UI, and local user-facing features such as history, favorites, Watch Later, and theme customization.

> **Project status:** Prototype / local demonstration. The recommendation catalog is a seeded demo database of 100 movies. This repository demonstrates application architecture and integration; it should not be presented as a production-scale recommendation service.

## Screenshots & Demo

Screenshots below were captured during local testing and show the current prototype UI and services.

### App experience

| Screen | Preview |
|---|---|
| Home / recommendation lounge | ![CineMesh home screen](screenshots/Home_Screen.webp) |
| Email login | ![Email login](screenshots/email_login.webp) |
| Email validation | ![Email validation](screenshots/Email_Precheck.webp) |
| Movie recommendations | ![Movie recommendation cards](screenshots/Home_Screen.webp) |
| Favorites | ![Saved favorite movies](screenshots/Favourite_movies.webp) |
| History | ![Conversation history](screenshots/History_Tab.webp) |
| Watch Later | ![Watch Later timeline](screenshots/Watch_Later.webp) |
| Movie link/search result | ![Movie link result](screenshots/Movie_link_result.webp) |
| Logout confirmation | ![Logout warning](screenshots/Logout_Warning.webp) |

### Themes & appearance

| Theme feature | Preview |
|---|---|
| Light mode | ![Light mode](screenshots/Light_Mode.webp) |
| Dark mode | ![Dark mode](screenshots/Dark_Mode.webp) |
| Theme selection panel | ![Theme selection](screenshots/Themes.webp) |
| Accent color customization | ![Accent color change](screenshots/Color_Theme_Change.webp) |

### Local services running

| Component | Preview |
|---|---|
| Recommendation backend | ![Backend terminal](screenshots/Backend_Terminal.webp) |
| API gateway | ![Gateway terminal](screenshots/Gateway_Terminal.webp) |
| ngrok tunnel for device testing | ![ngrok terminal](screenshots/Ngrok_terminal.webp) |

## Prototype features shown

- Flutter movie recommendation chat/lounge UI
- Recommendation requests routed through a local API gateway to a backend
- Seeded 100-movie demo catalog
- Firebase-based email authentication integration/screens
- Movie recommendation cards and external movie links
- Favorites / bookmarks
- Conversation history and AI memory/log view
- Watch Later list
- Light/dark appearance and selectable accent themes
- Local Windows testing and Android-device tunnel workflow

Feature availability and persistence may depend on the current implementation and Firebase configuration. The screenshots are evidence of the displayed local prototype UI, not a claim of production deployment.

## Architecture

```text
Flutter Frontend
      |
      v
FastAPI Gateway (port 5000)
      |
      v
FastAPI Recommendation Backend (port 7860)
      |
      v
SQLite seeded demo movie catalog
```

Firebase provides the frontend authentication/integration layer. ngrok can expose the gateway during local Android-device testing; it is not a production hosting solution.

## Run locally

### 1. Backend

```powershell
cd D:\github\CineMesh_Final_Project\backend
.\.venv\Scripts\Activate.ps1
python seed_demo_db.py
python -m uvicorn app:app --host 127.0.0.1 --port 7860
```

### 2. Gateway

Open a second PowerShell terminal:

```powershell
cd D:\github\CineMesh_Final_Project\gateway
.\.venv\Scripts\Activate.ps1
$env:VECTOR_CORE_URL="http://127.0.0.1:7860/api/recommendations"
$env:CINEMESH_API_KEY="local-dev-key-change-me"
python -m uvicorn main:app --host 127.0.0.1 --port 5000
```

### 3. Flutter on Windows

Open a third terminal:

```powershell
cd D:\github\CineMesh_Final_Project\frontend
flutter pub get
flutter run -d windows --dart-define=CINE_MESH_GATEWAY_URL=http://127.0.0.1:5000 --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

### 4. Flutter on Android

For a physical Android device, expose the gateway port with ngrok:

```powershell
ngrok http 5000
```

Then use the current HTTPS forwarding URL from ngrok:

```powershell
cd D:\github\CineMesh_Final_Project\frontend
flutter run -d android --dart-define=CINE_MESH_GATEWAY_URL=https://YOUR-CURRENT-NGROK-URL --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

Replace the placeholder with your active tunnel URL. See [`frontend/docs/NGROK_ANDROID.md`](frontend/docs/NGROK_ANDROID.md) for details.

## Documentation

- [Frontend setup and run guide](frontend/README.md)
- [Firebase setup (Windows / Flutter)](frontend/docs/FIREBASE_WINDOWS.md)
- [ngrok Android testing guide](frontend/docs/NGROK_ANDROID.md)
- [Flutter source structure](frontend/lib/README.md)
- [Backend documentation](backend/README.md)
- [Gateway documentation](gateway/README.md)

## Security & limitations

- The API key shown in local run commands is a demo placeholder. A key embedded in a Flutter client is not a secure production secret.
- Keep `.env` files, service-account JSON, private keys, ngrok authtokens, and other credentials out of Git.
- The local SQLite catalog and local server setup are for demonstration/testing.
- Firebase configuration must be generated for your own Firebase project.
- This project is not a production deployment or a claim of large-scale AI inference.

## Possible extensions

- Replace the seeded demo catalog with a larger maintained movie dataset
- Improve semantic recommendation and conversational context handling
- Add richer movie metadata and poster integrations
- Add recommendation evaluation and automated backend tests
- Deploy backend and gateway with proper secrets management, authentication, rate limiting, and monitoring
- Add CI checks and a reproducible setup workflow

## License

Add a license file if you intend to publish this repository under a specific open-source license.
