# CineMesh API Gateway

The `gateway/` directory contains the FastAPI gateway layer. The Flutter app sends requests to this service; the gateway validates/handles the app-facing request and forwards recommendation work to the backend.

## Responsibilities

- Provide the app-facing API endpoint.
- Apply the configured API-key check used by the local demo.
- Forward recommendation requests to the backend service.
- Keep the client-facing URL separate from the backend's internal URL.
- Include related registry/security demonstration code (including `CinemaTierRegistry.sol`, where applicable).

> This is prototype/local-development security plumbing. A hard-coded or demo API key, permissive local configuration, or an exposed tunnel must not be treated as production security.

## Requirements

- Python compatible with `requirements.txt`
- Backend service running at port `7860`
- Windows PowerShell for the commands below

## First-time setup

```powershell
cd D:\github\CineMesh_Final_Project\gateway
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

## Configure and start the gateway

Open a second PowerShell terminal after starting the backend. Then run:

```powershell
cd D:\github\CineMesh_Final_Project\gateway
.\.venv\Scripts\Activate.ps1
$env:VECTOR_CORE_URL="http://127.0.0.1:7860/api/recommendations"
$env:CINEMESH_API_KEY="local-dev-key-change-me"
python -m uvicorn main:app --host 127.0.0.1 --port 5000
```

Gateway address: `http://127.0.0.1:5000`

Environment variables are set for the current PowerShell session only. Set them again in a new terminal, or use a local ignored `.env` file only if the code supports loading one. Never commit real credentials.

## Local request flow

```text
Flutter frontend
    │  CINE_MESH_GATEWAY_URL=http://127.0.0.1:5000
    ▼
Gateway :5000
    │  VECTOR_CORE_URL=http://127.0.0.1:7860/api/recommendations
    ▼
Backend :7860
```

## API key

The Flutter run command passes a matching development key using `--dart-define`. This is convenient for a prototype but a key embedded in a client app can be extracted; it is not a secure secret-storage strategy for a public production app.

## Troubleshooting

- **Connection refused:** start the backend first, then the gateway.
- **Gateway cannot forward requests:** verify `VECTOR_CORE_URL` includes the correct backend route and port.
- **Unauthorized response:** make sure `CINEMESH_API_KEY` in the gateway matches `CINE_MESH_API_KEY` passed to Flutter.
- **CORS preflight issue:** verify the gateway's CORS middleware and HTTP method handling; browser/web builds may issue an `OPTIONS` request before the actual API call.
