import { createHmac, timingSafeEqual } from "node:crypto";
import { z } from "zod";

const identifier = z.union([z.string().trim().min(1).max(200), z.int()]).transform(String);
const envelope = z.object({
  unique_id: identifier,
  event: z.string(),
  data: z.looseObject({}),
});
const email = z.email().max(254);

export function validScalevSignature(body, signature, secret) {
  if (!Buffer.isBuffer(body) || !signature || !secret) return false;
  const actual = Buffer.from(signature, "base64");
  const expected = createHmac("sha256", secret).update(body).digest();
  return actual.length === expected.length && timingSafeEqual(actual, expected);
}

export function parseScalevEvent(body) {
  const event = envelope.parse(JSON.parse(body.toString("utf8")));
  if (event.event !== "payment.received" && event.event !== "order.created") return null;

  const orderKey = identifier.parse(event.data.id);
  if (event.event === "payment.received") {
    if (!["paid", "settled"].includes(event.data.payment_status)) return null;

    return {
      event_key: event.unique_id,
      kind: event.event,
      order_key: orderKey,
      email_address: null,
      customer_name: null,
      purchased_variant: null,
    };
  }
  const rawEmail = event.data.customer?.email || event.data.destination_address?.email;
  const parsedEmail = email.safeParse(
    typeof rawEmail === "string" ? rawEmail.trim().toLowerCase() : "",
  );
  const name = event.data.customer?.name;
  const lines = event.data.orderlines;
  const variant = identifier.safeParse(
    Array.isArray(lines) && lines.length === 1 ? lines[0]?.variant_unique_id : undefined,
  );
  return {
    event_key: event.unique_id,
    kind: event.event,
    order_key: orderKey,
    email_address: parsedEmail.success ? parsedEmail.data : null,
    customer_name: typeof name === "string" ? name.trim().slice(0, 200) || null : null,
    purchased_variant: variant.success ? variant.data : null,
  };
}
