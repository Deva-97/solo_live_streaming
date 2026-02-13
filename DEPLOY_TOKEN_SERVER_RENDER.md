# Permanent Token Backend (Render) - Step by Step

This deploys `token_server` on a stable public URL so your APK works for recruiter testing without keeping your laptop/ngrok running.

## 1) Push code to GitHub

Push the latest project (including `token_server/` and `render.yaml`) to your repository.

## 2) Create Render service

1. Open `https://dashboard.render.com`
2. `New` -> `Blueprint`
3. Connect your GitHub repo
4. Render will detect `render.yaml` and propose service:
   - `solo-live-token-server`
   - `rootDir: token_server`
5. Click `Apply`

## 3) Set required environment variables in Render

In Render service -> `Environment`, set:

- `LIVEKIT_URL`
- `LIVEKIT_API_KEY`
- `LIVEKIT_API_SECRET`
- `FIREBASE_SERVICE_ACCOUNT_BASE64`

Where to get `FIREBASE_SERVICE_ACCOUNT_BASE64`:

```powershell
$path = "C:\Users\deva\Downloads\solo-live-streaming-firebase-adminsdk-fbsvc-17e2a3f6f1.json"
[Convert]::ToBase64String([IO.File]::ReadAllBytes($path))
```

Copy the output and paste into Render env var.

## 4) Verify backend health

After deploy finishes, open:

`https://<your-render-service>.onrender.com/health`

Expected:

`{"ok":true}`

## 5) Point app to permanent backend

Update `local.env.json`:

```json
{
  "TOKEN_API_BASE_URL": "https://<your-render-service>.onrender.com",
  "LIVEKIT_URL": "wss://<your-livekit-url>"
}
```

## 6) Build recruiter APK

```powershell
flutter build apk --release --dart-define-from-file=local.env.json
```

APK output:

`build/app/outputs/flutter-apk/app-release.apk`

## 7) Quick final checks

1. Register/login works
2. Host start live works
3. Room appears in live rooms list
4. Viewer can open/watch
5. Host can end live
6. No crash in basic flow

## Notes

- Free Render services can sleep when idle. First request may be slow.
- For stricter reliability during interview, open `/health` once before demo.
