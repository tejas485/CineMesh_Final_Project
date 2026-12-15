# CineMesh — Local Integrated Testing Prototype

A Flutter movie-discovery UI with Firebase email authentication/Firestore user data, a local FastAPI API Gateway, and a Python recommendation backend backed by a 100-entry SQLite demo movie catalog.

> This is an integration/testing prototype. The 100 movie records are unique titles with synthetic demo metadata/synopses, not a verified movie dataset. Firebase settings are inherited from the supplied Flutter project; confirm that your Firebase project has Email/Password enabled and Firestore rules configured.

## Local architecture

- **Flutter frontend:** Firebase email login/verification, dashboard/chat, movie recommendation cards, history/favorites/watch-later UI, notifications, and the optional Kaggle workspace UI.
- **Firebase:** account authentication and user-specific Firestore records (history/bookmarks). It does not host the backend movie catalog.
- **Backend (port 7860):** SQLite movie catalog, metadata-based recommendation fallback, optional Gemini intent extraction and optional Sentence Transformer embeddings.
- **API Gateway (port 5000):** local API-key check and forwards recommendation requests to the backend. Firebase ID token is forwarded as a header, but the prototype Gateway does not validate it server-side.
- **Kaggle workspace:** remains a separate optional feature and may still ask for Kaggle credentials. It is not needed for local movie chat/recommendations.
- **ngrok:** not needed when Flutter and the APIs run on the same PC/emulator.

## Windows PowerShell — 3 terminals

Run each terminal from the project root `D:\github\CineMesh_Final_Project`.

### Terminal 1 — Backend

```powershell
cd D:\github\CineMesh_Final_Project\backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
python seed_demo_db.py
python -m uvicorn app:app --host 127.0.0.1 --port 7860
```

If PowerShell blocks activation, run `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` and retry. The seeder creates 100 demo records; if a database exists with fewer than 100 records, it replaces that demo DB with the 100-entry catalog. To intentionally rebuild later: `python seed_demo_db.py --reset`.

Check backend: `http://127.0.0.1:7860/health` (should report `movie_count: 100`), `/api/movies`, and `/docs`.

### Terminal 2 — API Gateway

```powershell
cd D:\github\CineMesh_Final_Project\gateway
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
$env:VECTOR_CORE_URL="http://127.0.0.1:7860/api/recommendations"
$env:CINEMESH_API_KEY="local-dev-key-change-me"
python -m uvicorn main:app --host 127.0.0.1 --port 5000
```

Check Gateway: `http://127.0.0.1:5000/health` and `/docs`.

### Terminal 3 — Flutter

```powershell
cd D:\github\CineMesh_Final_Project\frontend
flutter pub get
flutter analyze
flutter run --dart-define=CINE_MESH_GATEWAY_URL=http://127.0.0.1:5000 --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

Use the above for **Windows desktop Flutter**. For an **Android emulator**, the host PC is reached through `10.0.2.2`:

```powershell
flutter run --dart-define=CINE_MESH_GATEWAY_URL=http://10.0.2.2:5000 --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

For a physical phone, use the PC's LAN IPv4 address and ensure both devices are on the same network. The Gateway currently binds to localhost; for phone testing change its host to `0.0.0.0` and allow port 5000 through Windows Firewall, or use a secure tunnel. Local desktop/emulator tests do not need ngrok.

## API smoke test (optional extra PowerShell window)

```powershell
$body = @{ history = @(); user_query = 'recommend immersive science fiction and alien worlds'; top_n = 5 } | ConvertTo-Json -Depth 6
Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:5000/api/gateway/recommendations' -Headers @{ 'X-CineMesh-API-Key'='local-dev-key-change-me' } -ContentType 'application/json' -Body $body
```

Expected response has `ai_response` and a `movies` list. Check `/health` on both services before testing Flutter.

## Firebase

Firebase initialization/config is preserved from the provided Flutter source. In Firebase Console, enable Email/Password under Authentication and check Firestore security rules for the `cinema_users/{uid}` documents. Firebase Auth/Firestore are cloud services, so they require internet; the backend and Gateway remain local. Never commit private Firebase service-account credentials or real API secrets.

## Limitations / test scope

- The catalog is 100 distinct title entries, with placeholder metadata designed to exercise UI/API behavior—not real-world accuracy.
- Without `GEMINI_API_KEY` the backend uses a basic intent/keyword fallback. Sentence Transformers may download its model on first use; if unavailable, fallback ranking is used.
- Gateway's demo API key is hard-coded/configurable for local testing and is not production security.
- Firebase ID token forwarding is present but backend verification is not implemented.
- Blockchain/wallet tier checks and Kaggle remote kernel workflow are separate experimental features, not required for local chat.
- Before public GitHub push, review Firebase config, secrets, database size, and any user data. Demo SQLite DB is ignored by Git; the seeder regenerates it locally.
