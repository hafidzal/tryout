import { admin, auth } from "../config/supabase.mjs";

async function loadParticipant(req) {
  const token = req.headers.authorization?.replace(/^Bearer\s+/i, "");
  if (!token) throw Object.assign(new Error("Sesi masuk diperlukan."), { status: 401 });

  const {
    data: { user },
    error,
  } = await auth.auth.getUser(token);
  if (error || !user?.email)
    throw Object.assign(new Error("Sesi masuk tidak berlaku."), { status: 401 });

  const { data: participant, error: dbError } = await admin
    .from("allowed_participants")
    .select("id,role,auth_user_id,active_session_token,is_active,full_name")
    .eq("email", user.email.trim().toLowerCase())
    .eq("is_active", true)
    .maybeSingle();

  if (dbError) throw dbError;
  if (!participant)
    throw Object.assign(new Error("Email ini belum memiliki akses aktif."), { status: 403 });
  return { user, participant };
}

export function identity({ allowUnlinked = false, requireSession = true } = {}) {
  return async (req, res, next) => {
    try {
      const { user, participant } = await loadParticipant(req);
      if (!allowUnlinked && participant.auth_user_id !== user.id) {
        return res
          .status(401)
          .json({ error: "Akun Auth belum ditautkan. Coba buka kembali tautan masuk terbaru." });
      }
      if (
        requireSession &&
        (!req.cookies.active_session_token ||
          req.cookies.active_session_token !== participant.active_session_token)
      ) {
        return res.status(401).json({ error: "Sesi aktif sudah berganti. Silakan masuk lagi." });
      }
      req.user = user;
      req.participant = participant;
      next();
    } catch (error) {
      if (error?.status) return res.status(error.status).json({ error: error.message });
      next(error);
    }
  };
}

export const requireIdentity = identity();
