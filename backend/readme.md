# CineMesh Backend

The `backend/` directory contains the local FastAPI movie-catalog/recommendation service used by the CineMesh prototype. It is the data/API layer behind the gateway and uses a small seeded demo catalog (100 sample movies).

## Responsibilities

- Expose the movie recommendation endpoint consumed by the gateway.
- Read movie records from the local SQLite demo database.
- Provide a repeatable database seed step for a clean local setup.
- Run independently from the Flutter client.

> Prototype note: this is a local demonstration backend, not a production-hosted service. The sample catalog and recommendation logic should not be described as a large-scale trained recommendation model.

## Requirements

- Windows PowerShell (commands below are Windows-oriented)
- Python version compatible with the checked-in dependencies
- Python packages from `requirements.txt`

## First-time setup

From the repository root:

```powershell
cd D:\github\CineMesh_Final_Project\backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

If PowerShell blocks activation, use the current terminal session's execution-policy workaround only if permitted by your machine policy; alternatively invoke the venv Python directly:

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

## Seed the demo database

```powershell
cd D:\github\CineMesh_Final_Project\backend
.\.venv\Scripts\Activate.ps1
python seed_demo_db.py
```

The seed script creates or populates the local demo database. If it reports that the database already contains 100 movies, the seed step is already complete.

Generated SQLite database files are local runtime artifacts. Keep them out of Git unless the repository intentionally distributes a small, sanitized sample database.

## Start the API

```powershell
cd D:\github\CineMesh_Final_Project\backend
.\.venv\Scripts\Activate.ps1
python -m uvicorn app:app --host 127.0.0.1 --port 7860
```

The backend listens locally at `http://127.0.0.1:7860`. Keep this terminal open while testing the app.

## Request path

```text
Flutter app → Gateway (port 5000) → Backend recommendations API (port 7860) → demo catalog
```

The Flutter client should normally call the gateway rather than connect directly to this backend.

## Troubleshooting

- **Port 7860 already in use:** stop the old process or select another port and update the gateway's `VECTOR_CORE_URL`.
- **Missing package/module:** activate the backend virtual environment and run `pip install -r requirements.txt`.
- **Database is empty or missing:** run `python seed_demo_db.py` again.
- **API not reachable:** confirm Uvicorn is still running and the gateway URL points to `http://127.0.0.1:7860/api/recommendations`.

## API documentation

When the FastAPI app is running, try:

- API root/docs: `http://127.0.0.1:7860/docs`
- OpenAPI schema: `http://127.0.0.1:7860/openapi.json`

Check the actual routes in the current `app.py` if endpoint names change.
