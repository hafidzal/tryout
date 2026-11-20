import { createHmac, randomUUID } from "node:crypto";
import { z } from "zod";
import { config } from "../server/config/env.mjs";
import { scalev } from "../server/payments/scalev-config.mjs";

if (scalev.mode !== "simulate") throw new Error("Set SCALEV_MODE=simulate dengan Supabase lokal.");
const email = z.email().parse(process.argv[2]?.trim().toLowerCase());
const id = `local-${randomUUID()}`;

const events = [
  {
    unique_id: randomUUID(),
    event: "payment.received",
    data: { id, payment_status: "paid" },
  },
  {
    unique_id: randomUUID(),
    event: "order.created",
    data: {
      id,
      customer: { email, name: "Peserta Tes Lokal" },
      orderlines: [{ variant_unique_id: scalev.variant }],
    },
  },
];

for (const event of [...events, events[0]]) {
  const body = JSON.stringify(event);
  const signature = createHmac("sha256", scalev.secret).update(body).digest("base64");
  const response = await fetch(`http://127.0.0.1:${config.port}/api/webhooks/scalev`, {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-Scalev-Hmac-Sha256": signature },
    body,
  });
  if (!response.ok) throw new Error(`Simulasi gagal: ${response.status} (${event.event})`);
}
console.log(
  `Pembayaran simulasi diterima (${id}). Setelah aktivasi, minta OTP di /login dan buka inbox lokal Supabase.`,
);
