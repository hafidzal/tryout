import { admin } from "../config/supabase.mjs";
import { scalev } from "./scalev-config.mjs";

async function fulfillOrder(order) {
  const { error: authError } = await admin.auth.admin.createUser({
    email: order.buyer_email,
    email_confirm: false,
  });
  if (authError && !["email_exists", "user_already_exists"].includes(authError.code)) {
    throw authError;
  }

  const { error } = await admin.rpc("activate_scalev_order", {
    order_key: order.order_id,
    lease_attempt: order.attempts,
  });
  if (error) throw error;
}

export function startScalevWorker() {
  if (scalev.mode === "disabled") return () => {};
  let running = false;
  let stopped = false;

  async function processOrders() {
    if (running || stopped) return;
    running = true;
    try {
      for (let index = 0; index < 10 && !stopped; index += 1) {
        const { data: order, error } = await admin
          .rpc("claim_scalev_order", { expected_variant: scalev.variant })
          .maybeSingle();
        if (error) throw error;
        if (!order) break;

        try {
          await fulfillOrder(order);
        } catch (error) {
          const code = error.code ?? error.name ?? "unknown";
          console.error("Scalev fulfillment failed", order.order_id, code);
          const { error: updateError } = await admin
            .from("scalev_orders")
            .update({ last_error: String(code).slice(0, 100) })
            .eq("order_id", order.order_id)
            .eq("attempts", order.attempts)
            .is("activated_at", null);
          if (updateError) throw updateError;
        }
      }
    } catch (error) {
      console.error("Scalev worker error", error.code ?? error.name ?? "unknown");
    } finally {
      running = false;
    }
  }

  const timer = setInterval(() => void processOrders(), 5000);
  timer.unref();
  void processOrders();
  return () => {
    stopped = true;
    clearInterval(timer);
  };
}
