import { config } from "../config/env.mjs";

const mode = process.env.SCALEV_MODE ?? "disabled";
const secret = process.env.SCALEV_WEBHOOK_SIGNING_SECRET;
const variant = process.env.SCALEV_VARIANT_ID;
const isLoopback = (value) => ["localhost", "127.0.0.1", "[::1]"].includes(new URL(value).hostname);

if (!["disabled", "live", "simulate"].includes(mode)) {
  throw new Error("SCALEV_MODE tidak valid.");
}
if (mode === "live" && (!config.production || !secret || !variant)) {
  throw new Error(
    "Mode Scalev live memerlukan NODE_ENV=production, signing secret, dan ID varian.",
  );
}
if (
  mode === "simulate" &&
  (config.production ||
    !config.origin ||
    !isLoopback(config.origin) ||
    !config.supabaseUrl ||
    !isLoopback(config.supabaseUrl) ||
    !config.frontendSupabaseUrl ||
    !isLoopback(config.frontendSupabaseUrl))
) {
  throw new Error("Simulasi Scalev hanya tersedia dengan aplikasi dan Supabase lokal.");
}

export const scalev = {
  mode,
  variant: mode === "simulate" ? "local-tryout" : variant,
  secret: mode === "simulate" ? "tryout-local-simulator-v1" : secret,
};
