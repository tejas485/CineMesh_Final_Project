# ngrok Setup for CineMesh Android Testing

Use ngrok when the CineMesh backend and gateway are running on your Windows PC, but the Flutter app is running on a physical Android phone. The phone's `localhost` refers to the phone itself, not your PC.

This is a development tunnel—not a production hosting or security solution.

## 1. Start the local backend and gateway

Start the backend in PowerShell terminal 1:

```powershell
cd D:\github\CineMesh_Final_Project\backend
.\.venv\Scripts\Activate.ps1
python seed_demo_db.py
python -m uvicorn app:app --host 127.0.0.1 --port 7860
```

Start the gateway in PowerShell terminal 2:

```powershell
cd D:\github\CineMesh_Final_Project\gateway
.\.venv\Scripts\Activate.ps1
$env:VECTOR_CORE_URL="http://127.0.0.1:7860/api/recommendations"
$env:CINEMESH_API_KEY="local-dev-key-change-me"
python -m uvicorn main:app --host 127.0.0.1 --port 5000
```

Check that the gateway is reachable locally using its documented health/status route or API docs, if available. Confirm the gateway can call the backend before opening a tunnel.

## 2. Install and start ngrok

Install ngrok using the current official instructions:

https://ngrok.com/docs/getting-started/

Sign in and configure your ngrok authtoken if required by your account:

```powershell
ngrok config add-authtoken YOUR_NGROK_AUTHTOKEN
```

Keep the authtoken private. Do not put it in Git, screenshots, or public README examples.

Expose the gateway port—not the backend port—because the Flutter app is configured to call the gateway:

```powershell
ngrok http 5000
```

ngrok prints a forwarding URL similar to:

```text
https://example-subdomain.ngrok-free.app
```

Use the current URL shown by your ngrok session. Free/tunnel URLs can change between sessions.

The local ngrok inspection dashboard is usually available at:

```text
http://127.0.0.1:4040
```

## 3. Run Flutter on Android using the tunnel

Open a third PowerShell terminal:

```powershell
cd D:\github\CineMesh_Final_Project\frontend
flutter pub get
flutter run -d android --dart-define=CINE_MESH_GATEWAY_URL=https://YOUR-CURRENT-NGROK-URL --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

Replace `YOUR-CURRENT-NGROK-URL` with the HTTPS forwarding hostname printed by ngrok. Do not include placeholder text or an extra trailing path unless your gateway expects one.

For a Windows desktop run, use the local gateway URL instead:

```powershell
flutter run -d windows --dart-define=CINE_MESH_GATEWAY_URL=http://127.0.0.1:5000 --dart-define=CINE_MESH_API_KEY=local-dev-key-change-me
```

## 4. Troubleshooting

- **Connection refused / timeout:** Check that backend (7860) and gateway (5000) are still running.
- **Tunnel URL no longer works:** Restart ngrok and update the Flutter `--dart-define` URL.
- **API key error:** Ensure the gateway and Flutter run use the same demo key value.
- **Android still uses localhost:** Check that `CINE_MESH_GATEWAY_URL` is set to the current HTTPS ngrok URL in the `flutter run` command.
- **Backend request fails through gateway:** Test the backend endpoint and gateway locally first, then test through ngrok.
- **CORS or HTTP issues:** Android native Flutter requests are not browser requests, so browser CORS settings usually aren't the cause of native HTTP failures. Web builds have browser CORS requirements.
- **ngrok warning/interstitial:** Some free-tier tunnels may display an interstitial for browser navigation. Test the API from the Flutter client and check ngrok's request inspection UI.

Stop ngrok with `Ctrl+C`. Stop the backend and gateway with `Ctrl+C` in their respective terminals.

## Security reminders

- The example API key is a local-demo placeholder, not a production secret.
- A key compiled into a Flutter client can be extracted; it does not provide strong client authentication.
- Do not tunnel an unprotected production service or expose admin endpoints.
- Apply authentication, rate limiting, validation, and appropriate data-access rules before public deployment.

## Official reference

- [ngrok getting started](https://ngrok.com/docs/getting-started/)
