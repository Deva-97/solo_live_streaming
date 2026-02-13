# Solo Live Streaming

Minimal Android app with:
1. Register/Login/Logout (Firebase Auth)
2. Host can start/end live
3. Viewers can see live rooms list
4. Viewers can open room and watch host stream

Architecture:
- `provider` for state management
- clean architecture per feature (`domain`, `data`, `presentation`)

## Important Requirement Compliance

- App **does not generate LiveKit tokens locally**.
- App always requests tokens from backend endpoint:
  - `GET /token?uid={uid}&room={roomName}&role=host|viewer`
- Backend validates Firebase ID token and enforces host/viewer role rules.

## Firestore Contract

Collection: `rooms`

Fields:
- `roomId`
- `hostUid`
- `hostName`
- `status` (`live` or `ended`)
- `createdAt`
- `livekitRoomName`

## Setup

1. Flutter dependencies:
```bash
flutter pub get
```

2. Firebase:
- Add `android/app/google-services.json`
- Enable Email/Password in Firebase Auth
- Create Firestore database
- Deploy rules:
```bash
firebase deploy --only firestore:rules
```

3. Setup token backend (without upgrading Firebase plan)

Use `token_server/` as a standalone backend.

```bash
npm --prefix token_server install
```

Create `token_server/.env` from `token_server/.env.example` and fill:
- `LIVEKIT_URL`
- `LIVEKIT_API_KEY`
- `LIVEKIT_API_SECRET`
- one Firebase credential option (`FIREBASE_SERVICE_ACCOUNT_JSON` or `FIREBASE_SERVICE_ACCOUNT_BASE64`)

Run locally:
```bash
npm --prefix token_server start
```

For real device testing, expose local server with tunnel (example ngrok):
```bash
ngrok http 8080
```

Use ngrok URL as `TOKEN_API_BASE_URL`.

Alternative (if you upgrade later): deploy Firebase function backend (`functions/`):
```bash
npm --prefix functions install
npm --prefix functions run build
firebase functions:secrets:set LIVEKIT_API_KEY
firebase functions:secrets:set LIVEKIT_API_SECRET
```

Create `functions/.env`:
```env
LIVEKIT_URL=wss://<your-livekit-url>
```

Deploy:
```bash
firebase deploy --only functions
```

4. Runtime env

Copy `local.env.example.json` to `local.env.json` and fill:
- `TOKEN_API_BASE_URL`
- `LIVEKIT_URL`

Run:
```bash
flutter run -d <device_id> --dart-define-from-file=local.env.json
```

Build release APK:
```bash
flutter build apk --release --dart-define-from-file=local.env.json
```

APK output:
`build/app/outputs/flutter-apk/app-release.apk`

## Host vs Viewer Definition

- Host: authenticated user who owns the room (`room.hostUid`), can request `role=host` token and publish.
- Viewer: authenticated user requesting `role=viewer`, can subscribe and watch only.
- Backend enforces:
  - host token only for room owner
  - room must be live

## GitHub Safety

Keep local only:
- `android/app/google-services.json`
- `local.env.json`
- `functions/.env`

These are already in `.gitignore`.
