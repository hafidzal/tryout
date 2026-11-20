import fs from "node:fs";
import path from "node:path";

if (process.env.NODE_ENV !== "production") {
  for (const file of [".env.development.local", ".env.local"]) {
    const envPath = path.resolve(process.cwd(), file);
    if (!fs.existsSync(envPath)) continue;
    for (const line of fs.readFileSync(envPath, "utf8").split(/\r?\n/)) {
      const match = line.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$/);
      if (match && process.env[match[1]] === undefined) {
        process.env[match[1]] = match[2].replace(/^['"]|['"]$/g, "");
      }
    }
  }
}

const production = process.env.NODE_ENV === "production";
const origin = process.env.APP_ORIGIN ?? (production ? undefined : "http://localhost:3000");
if (production && (!origin || new URL(origin).protocol !== "https:")) {
  throw new Error("APP_ORIGIN harus berisi URL HTTPS pada production.");
}

export const config = {
  origin,
  production,
  port: Number(process.env.PORT ?? 3001),
  supabaseUrl: process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL,
  frontendSupabaseUrl: process.env.VITE_SUPABASE_URL,
  publishableKey:
    process.env.SUPABASE_PUBLISHABLE_KEY ??
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ??
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ??
    process.env.VITE_SUPABASE_PUBLISHABLE_KEY,
  serviceRoleKey: process.env.SUPABASE_SERVICE_ROLE_KEY,
};
