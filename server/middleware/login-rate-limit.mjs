const windowMs = 5 * 60 * 1000;
const maxRequests = 20;
const maxTrackedAddresses = 10_000;
const retryMessage = "Terlalu banyak permintaan masuk. Coba lagi sebentar.";

export function createLoginRateLimit() {
  const requests = new Map();
  let nextCleanup = 0;

  return (req, res, next) => {
    const now = Date.now();
    if (now >= nextCleanup) {
      for (const [address, entry] of requests) {
        if (entry.expiresAt <= now) requests.delete(address);
      }
      nextCleanup = now + windowMs;
    }

    const address = req.ip;
    let entry = requests.get(address);
    if (!entry || entry.expiresAt <= now) {
      if (!entry && requests.size >= maxTrackedAddresses) {
        res.set("Retry-After", String(Math.ceil((nextCleanup - now) / 1000)));
        return res.status(429).json({ error: retryMessage });
      }
      entry = { count: 0, expiresAt: now + windowMs };
      requests.set(address, entry);
    }

    if (entry.count >= maxRequests) {
      res.set("Retry-After", String(Math.ceil((entry.expiresAt - now) / 1000)));
      return res.status(429).json({ error: retryMessage });
    }

    entry.count += 1;
    next();
  };
}
