import { raw, Router } from "express";
import { admin } from "../config/supabase.mjs";
import { scalev } from "../payments/scalev-config.mjs";
import { parseScalevEvent, validScalevSignature } from "../payments/scalev-events.mjs";

export const router = Router();

router.post(
  "/api/webhooks/scalev",
  raw({ type: "application/json", limit: "1mb" }),
  async (req, res) => {
    if (scalev.mode === "disabled") return res.sendStatus(404);
    if (
      scalev.mode === "simulate" &&
      !["127.0.0.1", "::1", "::ffff:127.0.0.1"].includes(req.socket.remoteAddress)
    ) {
      return res.sendStatus(403);
    }
    if (!validScalevSignature(req.body, req.get("X-Scalev-Hmac-Sha256"), scalev.secret)) {
      return res.sendStatus(401);
    }

    let event;
    try {
      event = parseScalevEvent(req.body);
    } catch {
      return res.sendStatus(400);
    }
    if (!event) return res.sendStatus(204);
    const { error } = await admin.rpc("record_scalev_event", event);
    if (error) {
      console.error("Scalev inbox unavailable", error.code ?? "unknown");
      return res.sendStatus(503);
    }
    res.sendStatus(204);
  },
);
