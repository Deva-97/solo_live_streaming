const express = require('express');
const cors = require('cors');
const admin = require('firebase-admin');
const { AccessToken } = require('livekit-server-sdk');
require('dotenv').config();

const app = express();
app.use(cors());

function initFirebaseAdmin() {
  if (admin.apps.length > 0) {
    return;
  }

  const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  const serviceAccountBase64 = process.env.FIREBASE_SERVICE_ACCOUNT_BASE64;

  if (serviceAccountJson) {
    const credentials = JSON.parse(serviceAccountJson);
    admin.initializeApp({
      credential: admin.credential.cert(credentials),
    });
    return;
  }

  if (serviceAccountBase64) {
    const raw = Buffer.from(serviceAccountBase64, 'base64').toString('utf8');
    const credentials = JSON.parse(raw);
    admin.initializeApp({
      credential: admin.credential.cert(credentials),
    });
    return;
  }

  // Fallback: works if GOOGLE_APPLICATION_CREDENTIALS is set.
  admin.initializeApp();
}

initFirebaseAdmin();

const LIVEKIT_API_KEY = process.env.LIVEKIT_API_KEY || '';
const LIVEKIT_API_SECRET = process.env.LIVEKIT_API_SECRET || '';
const LIVEKIT_URL = process.env.LIVEKIT_URL || '';
const PORT = Number(process.env.PORT || 8080);

function sendError(res, status, message) {
  return res.status(status).json({ error: message });
}

function parseBearer(req) {
  const raw = req.headers.authorization;
  if (typeof raw !== 'string' || !raw.startsWith('Bearer ')) {
    return null;
  }
  return raw.slice('Bearer '.length).trim();
}

app.get('/health', (_, res) => {
  res.status(200).json({ ok: true });
});

app.get('/token', async (req, res) => {
  try {
    if (!LIVEKIT_API_KEY || !LIVEKIT_API_SECRET || !LIVEKIT_URL) {
      return sendError(res, 500, 'Server is not configured.');
    }

    const idToken = parseBearer(req);
    if (!idToken) {
      return sendError(res, 401, 'Missing Authorization Bearer token.');
    }

    const uid = String(req.query.uid || '').trim();
    const roomName = String(req.query.room || '').trim();
    const role = String(req.query.role || '').trim();
    if (!uid || !roomName || (role !== 'host' && role !== 'viewer')) {
      return sendError(res, 400, 'Invalid query. Required: uid, room, role.');
    }

    let authenticatedUid = '';
    try {
      const decoded = await admin.auth().verifyIdToken(idToken);
      authenticatedUid = decoded.uid;
    } catch (_) {
      return sendError(res, 401, 'Invalid Firebase ID token.');
    }

    if (uid !== authenticatedUid) {
      return sendError(res, 403, 'UID mismatch.');
    }

    const roomSnapshot = await admin
      .firestore()
      .collection('rooms')
      .where('livekitRoomName', '==', roomName)
      .limit(1)
      .get();

    if (roomSnapshot.empty) {
      return sendError(res, 404, 'Room not found.');
    }

    const roomData = roomSnapshot.docs[0].data();
    const roomStatus = String(roomData.status || '');
    const hostUid = String(roomData.hostUid || '');
    const hostName = String(roomData.hostName || '');

    if (roomStatus !== 'live') {
      return sendError(res, 404, 'Room is not live.');
    }

    if (role === 'host' && hostUid !== authenticatedUid) {
      return sendError(res, 403, 'Only host can request host token.');
    }

    const identity = authenticatedUid;
    const name = role === 'host' ? hostName || authenticatedUid : `viewer-${identity}`;

    const accessToken = new AccessToken(LIVEKIT_API_KEY, LIVEKIT_API_SECRET, {
      identity,
      name,
      ttl: 10 * 60,
    });

    accessToken.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: role === 'host',
      canSubscribe: true,
    });

    const token = await accessToken.toJwt();
    return res.status(200).json({
      token,
      roomName,
      participantIdentity: identity,
      role,
      livekitUrl: LIVEKIT_URL,
    });
  } catch (_) {
    return sendError(res, 500, 'Internal server error.');
  }
});

app.listen(PORT, () => {
  console.log(`Token server listening on port ${PORT}`);
});
