import { onRequest } from "firebase-functions/v2/https";
import { defineSecret, defineString } from "firebase-functions/params";

import { tokenHandler } from "./token";

const livekitApiKey = defineSecret("LIVEKIT_API_KEY");
const livekitApiSecret = defineSecret("LIVEKIT_API_SECRET");
const livekitUrl = defineString("LIVEKIT_URL");

export const token = onRequest(
  {
    region: "us-central1",
    cors: true,
    secrets: [livekitApiKey, livekitApiSecret],
  },
  async (req, res) => {
    await tokenHandler(req, res, {
      livekitApiKey: livekitApiKey.value(),
      livekitApiSecret: livekitApiSecret.value(),
      livekitUrl: livekitUrl.value(),
    });
  },
);
