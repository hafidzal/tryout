import { copyFile, mkdir } from "node:fs/promises";

const target = ".supabase-local/supabase";
await mkdir(`${target}/migrations`, { recursive: true });
await mkdir(`${target}/templates`, { recursive: true });

await copyFile("scripts/supabase-local.toml", `${target}/config.toml`);
await copyFile("deploy/templates/login-otp.html", `${target}/templates/login-otp.html`);

const migrations = [
  "20261118000000_initial.sql",
  "20261118000001_grant_api_access.sql",
  "20261118000002_seed_preview_questions.sql",
  "20261119000000_exam_hierarchy.sql",
  "20261119120000_secure_practice_attempts.sql",
  "20261120120000_scalev_fulfillment.sql",
];
for (const file of migrations) {
  await copyFile(`supabase/migrations/${file}`, `${target}/migrations/${file}`);
}

await copyFile(
  "supabase/seeds/kemala_nst1_latihan1.sql",
  `${target}/migrations/20261120120100_local_catalog.sql`,
);
await copyFile(
  "supabase/seeds/link_legacy_questions_to_kemala_nst1_latihan1.sql",
  `${target}/migrations/20261120120200_local_questions.sql`,
);
console.log(
  "Supabase lokal siap dikonfigurasi. Jalankan npx supabase start --workdir .supabase-local",
);
