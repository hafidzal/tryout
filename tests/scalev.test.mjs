import assert from "node:assert/strict";
import { createHmac } from "node:crypto";
import test from "node:test";
import { parseScalevEvent, validScalevSignature } from "../server/payments/scalev-events.mjs";

const asBody = (event, data) => Buffer.from(JSON.stringify({ unique_id: "event-1", event, data }));

test("Scalev signature covers the exact payload", () => {
  const body = asBody("payment.received", { id: "order-1", payment_status: "paid" });
  const signature = createHmac("sha256", "local-test").update(body).digest("base64");
  assert.equal(validScalevSignature(body, signature, "local-test"), true);
  assert.equal(
    validScalevSignature(Buffer.concat([body, Buffer.from(" ")]), signature, "local-test"),
    false,
  );
  assert.equal(validScalevSignature(body, "invalid", "local-test"), false);
});

test("Scalev activation probes do not require an order ID", () => {
  assert.equal(parseScalevEvent(asBody("business.test_event", {})), null);
  assert.throws(() => parseScalevEvent(asBody("order.created", {})));
  assert.throws(() => parseScalevEvent(asBody("payment.received", { payment_status: "paid" })));
});

test("only a paid or settled payment event can record payment", () => {
  for (const status of ["paid", "settled"]) {
    assert.equal(
      parseScalevEvent(asBody("payment.received", { id: "order-1", payment_status: status })).kind,
      "payment.received",
    );
  }
  assert.equal(
    parseScalevEvent(asBody("payment.received", { id: "order-1", payment_status: "unpaid" })),
    null,
  );
  assert.equal(
    parseScalevEvent(asBody("order.status_changed", { id: "order-1", status: "confirmed" })),
    null,
  );
});

test("checkout snapshots normalize email and require exactly one purchase line", () => {
  const data = {
    id: "order-1",
    customer: { email: "Test@Example.test " },
    orderlines: [{ variant_unique_id: "variant-1" }],
  };
  assert.equal(parseScalevEvent(asBody("order.created", data)).email_address, "test@example.test");
  assert.equal(parseScalevEvent(asBody("order.created", data)).purchased_variant, "variant-1");
  assert.equal(
    parseScalevEvent(
      asBody("order.created", { ...data, orderlines: [...data.orderlines, ...data.orderlines] }),
    ).purchased_variant,
    null,
  );
});
