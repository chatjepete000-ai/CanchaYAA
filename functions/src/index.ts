// ================================================================
// AVISOS PUSH CON LA APP CERRADA (requiere el plan Blaze de Firebase)
// ================================================================
//
// Cada vez que se crea un aviso en notifications/{id} (lo escriben el
// administrador o el propio jugador, validado por firestore.rules), esta
// función lo envía por Firebase Cloud Messaging a los teléfonos del
// destinatario registrados en users/{uid}/pushDevices.
//
// - Solo a dispositivos con enabled == true y token.
// - Borra los tokens que FCM marca como inválidos.
// - No envía recordatorios locales (match_reminder): el teléfono ya los
//   programa solo.
// - data.source = 'inbox' para que la app abierta no lo muestre dos
//   veces (ya lo muestra al leer la bandeja).
//
// Desplegar (ver docs/SEMANA_10.md):
//   cd functions && npm install && npm run build
//   firebase deploy --only functions
// ================================================================

import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

initializeApp();

const ANDROID_CHANNEL = "canchaya_high_importance";

/** Errores de FCM que indican un token que ya no sirve. */
const INVALID_TOKEN_CODES = new Set([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
]);

export const sendInboxPush = onDocumentCreated(
  { document: "notifications/{notificationId}", region: "us-central1" },
  async (event) => {
    const notification = event.data?.data();

    if (!notification) return;

    const recipient = String(notification.recipientUserId ?? "");
    const type = String(notification.type ?? "");

    if (!recipient || type === "match_reminder") return;

    const db = getFirestore();
    const devices = await db
      .collection("users")
      .doc(recipient)
      .collection("pushDevices")
      .where("enabled", "==", true)
      .get();

    const tokens = new Map<string, FirebaseFirestore.DocumentReference>();

    for (const doc of devices.docs) {
      const token = doc.get("fcmToken");
      if (typeof token === "string" && token.length > 0) {
        tokens.set(token, doc.ref);
      }
    }

    if (tokens.size === 0) return;

    const title = String(notification.title ?? "CanchaYA").slice(0, 120);
    const body = String(notification.body ?? "").slice(0, 600);

    const response = await getMessaging().sendEachForMulticast({
      tokens: [...tokens.keys()],
      notification: { title, body },
      data: {
        source: "inbox",
        notificationId: event.params.notificationId,
        route: "notifications",
        type,
        matchId: String(notification.matchId ?? ""),
      },
      android: {
        priority: "high",
        notification: { channelId: ANDROID_CHANNEL },
      },
      apns: {
        payload: { aps: { sound: "default" } },
      },
    });

    const cleanup: Promise<unknown>[] = [];

    response.responses.forEach((result, index) => {
      const code = result.error?.code;
      if (code && INVALID_TOKEN_CODES.has(code)) {
        const token = [...tokens.keys()][index];
        const ref = tokens.get(token);
        if (ref) cleanup.push(ref.delete());
      }
    });

    await Promise.all(cleanup);

    logger.info("Aviso enviado", {
      notificationId: event.params.notificationId,
      sent: response.successCount,
      failed: response.failureCount,
      removedTokens: cleanup.length,
    });
  },
);
