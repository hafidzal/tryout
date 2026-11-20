import { randomUUID } from "node:crypto";
import { Router } from "express";
import { admin } from "../config/supabase.mjs";
import { identity, requireIdentity } from "../middleware/identity.mjs";

export const router = Router();

router.post("/api/auth/request-link", async (req, res) => {
  const email = String(req.body?.email ?? "")
    .trim()
    .toLowerCase();
  if (!email.includes("@")) return res.status(400).json({ error: "Masukkan email yang valid." });
  const { data: participant, error } = await admin
    .from("allowed_participants")
    .select("id")
    .eq("email", email)
    .eq("is_active", true)
    .maybeSingle();
  if (error) return res.status(500).json({ error: "Akses email belum bisa diperiksa. Coba lagi." });
  if (!participant)
    return res
      .status(403)
      .json({ error: "Email ini belum mendapat akses. Hubungi pengelola latihan." });
  res.json({ ok: true });
});
const beforeSession = identity({ allowUnlinked: true, requireSession: false });

async function completeSession(req, res) {
  let participant = req.participant;

  if (participant.auth_user_id && participant.auth_user_id !== req.user.id) {
    return res
      .status(403)
      .json({ error: "Email ini sudah tertaut ke akun lain. Hubungi pengelola latihan." });
  }

  if (!participant.auth_user_id) {
    const { data: linked, error } = await admin
      .from("allowed_participants")
      .update({ auth_user_id: req.user.id })
      .eq("id", participant.id)
      .is("auth_user_id", null)
      .select("id,role,auth_user_id,active_session_token,is_active,full_name")
      .maybeSingle();
    if (error) return res.status(500).json({ error: "Akun Auth belum bisa ditautkan. Coba lagi." });

    if (linked) {
      participant = linked;
    } else {
      // Another callback may have linked the same whitelist row concurrently.
      const { data: current, error: lookupError } = await admin
        .from("allowed_participants")
        .select("id,role,auth_user_id,active_session_token,is_active,full_name")
        .eq("id", participant.id)
        .maybeSingle();
      if (lookupError)
        return res.status(500).json({ error: "Status akun belum bisa diperiksa. Coba lagi." });
      if (current?.auth_user_id !== req.user.id) {
        return res
          .status(403)
          .json({ error: "Email ini sudah tertaut ke akun lain. Hubungi pengelola latihan." });
      }
      participant = current;
    }
  }

  const token = randomUUID();
  const { error } = await admin
    .from("allowed_participants")
    .update({ active_session_token: token, last_login_at: new Date().toISOString() })
    .eq("id", participant.id)
    .eq("auth_user_id", req.user.id);
  if (error) return res.status(500).json({ error: "Sesi aman gagal dibuat." });
  res.cookie("active_session_token", token, {
    httpOnly: true,
    sameSite: "lax",
    secure: process.env.NODE_ENV === "production",
    maxAge: 7 * 86400000,
    path: "/",
  });
  res.json({ ok: true });
}

router.post("/api/auth/complete", beforeSession, completeSession);
router.post("/api/auth/admin/complete", beforeSession, (req, res) => {
  if (req.participant.role !== "admin") {
    return res.status(403).json({ error: "Akses admin diperlukan." });
  }
  return completeSession(req, res);
});
router.get("/api/auth/session", requireIdentity, (_req, res) => res.json({ ok: true }));

router.post("/api/auth/signout", (_req, res) => {
  res.clearCookie("active_session_token", { path: "/" });
  res.json({ ok: true });
});
