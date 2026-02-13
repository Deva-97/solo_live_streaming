import * as admin from "firebase-admin";
import { AccessToken } from "livekit-server-sdk";

if (admin.apps.length === 0) {
  admin.initializeApp();
}

type TokenRole = "host" | "viewer";

type TokenEnv = {
  livekitApiKey: string;
  livekitApiSecret: string;
  livekitUrl: string;
};

type TokenRequest = {
  method?: string;
  headers: {
    authorization?: string;
    [key: string]: string | string[] | undefined;
  };
  query: Record<string, unknown>;
};

type TokenResponse = {
  status(code: number): TokenResponse;
  json(body: unknown): void;
};

const sendError = (res: TokenResponse, status: number, message: string): void => {
  res.status(status).json({ error: message });
};

const getBearerToken = (req: TokenRequest): string | null => {
  const raw = req.headers.authorization;
  if (typeof raw !== "string" || !raw.startsWith("Bearer ")) {
    return null;
  }
  return raw.substring("Bearer ".length).trim();
};

const parseRole = (value: unknown): TokenRole | null => {
  if (value === "host" || value === "viewer") {
    return value;
  }
  return null;
};

export const tokenHandler = async (
  req: TokenRequest,
  res: TokenResponse,
  env: TokenEnv,
): Promise<void> => {
  if (req.method !== "GET") {
    sendError(res, 405, "Method not allowed.");
    return;
  }

  if (!env.livekitApiKey || !env.livekitApiSecret || !env.livekitUrl) {
    sendError(res, 500, "Server is not configured.");
    return;
  }

  const idToken = getBearerToken(req);
  if (!idToken) {
    sendError(res, 401, "Missing Authorization Bearer token.");
    return;
  }

  const uid = String(req.query.uid ?? "").trim();
  const roomName = String(req.query.room ?? "").trim();
  const role = parseRole(req.query.role);

  if (!uid || !roomName || role == null) {
    sendError(res, 400, "Invalid query. Required: uid, room, role.");
    return;
  }

  let authenticatedUid: string;
  try {
    const decoded = await admin.auth().verifyIdToken(idToken);
    authenticatedUid = decoded.uid;
  } catch {
    sendError(res, 401, "Invalid Firebase ID token.");
    return;
  }

  if (uid !== authenticatedUid) {
    sendError(res, 403, "UID mismatch.");
    return;
  }

  const roomSnapshot = await admin
    .firestore()
    .collection("rooms")
    .where("livekitRoomName", "==", roomName)
    .limit(1)
    .get();

  if (roomSnapshot.empty) {
    sendError(res, 404, "Room not found.");
    return;
  }

  const roomDoc = roomSnapshot.docs[0];
  const roomData = roomDoc.data();
  const roomStatus = String(roomData.status ?? "");
  const hostUid = String(roomData.hostUid ?? "");
  const hostName = String(roomData.hostName ?? "");

  if (roomStatus !== "live") {
    sendError(res, 404, "Room is not live.");
    return;
  }

  if (role === "host" && hostUid !== authenticatedUid) {
    sendError(res, 403, "Only host can request host token.");
    return;
  }

  const participantIdentity = authenticatedUid;
  const participantName =
    role === "host" ? hostName || authenticatedUid : `viewer-${authenticatedUid}`;

  const accessToken = new AccessToken(env.livekitApiKey, env.livekitApiSecret, {
    identity: participantIdentity,
    name: participantName,
    ttl: 10 * 60,
  });

  accessToken.addGrant({
    roomJoin: true,
    room: roomName,
    canPublish: role === "host",
    canSubscribe: true,
  });

  const token = await accessToken.toJwt();

  res.status(200).json({
    token,
    roomName,
    participantIdentity,
    role,
    livekitUrl: env.livekitUrl,
  });
};
