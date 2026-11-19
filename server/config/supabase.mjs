import { createClient } from "@supabase/supabase-js";
import { config } from "./env.mjs";

const { supabaseUrl, publishableKey, serviceRoleKey } = config;
if (!supabaseUrl || !publishableKey || !serviceRoleKey) {
  throw new Error("Konfigurasi URL, publishable key, dan service-role key Supabase belum lengkap.");
}

const options = { auth: { persistSession: false, autoRefreshToken: false } };
export const auth = createClient(supabaseUrl, publishableKey, options);
export const admin = createClient(supabaseUrl, serviceRoleKey, options);
