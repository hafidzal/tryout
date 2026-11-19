import { Router } from "express";
import { requireIdentity } from "../middleware/identity.mjs";

export const router = Router();

function requireAdmin(req, res, next) {
  if (req.participant.role !== "admin") {
    return res.status(403).json({ error: "Akses admin diperlukan." });
  }
  next();
}

router.get("/api/admin/check", requireIdentity, requireAdmin, (_req, res) => {
  res.json({ ok: true });
});

router.post("/api/admin/import", requireIdentity, requireAdmin, (_req, res) => {
  res.status(501).json({ error: "Impor CSV tersedia setelah modul admin diaktifkan." });
});
