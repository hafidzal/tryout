import path from "node:path";
import { fileURLToPath } from "node:url";
import cookieParser from "cookie-parser";
import cors from "cors";
import express from "express";
import { config } from "./config/env.mjs";
import { startScalevWorker } from "./payments/scalev-worker.mjs";
import { router as adminRoutes } from "./routes/admin.mjs";
import { router as authRoutes } from "./routes/auth.mjs";
import { router as catalogRoutes } from "./routes/catalog.mjs";
import { router as practiceRoutes } from "./routes/practice.mjs";
import { router as scalevRoutes } from "./routes/scalev.mjs";

export function createApp({ serveDist = true } = {}) {
  const app = express();
  app.disable("x-powered-by");
  if (config.production) {
    // The production app port is published on loopback behind one reverse proxy.
    app.set("trust proxy", 1);
  }
  app.use(cors({ origin: config.origin, credentials: true }));
  app.use(scalevRoutes);
  app.use(express.json({ limit: "1mb" }));
  app.use(cookieParser());
  app.use("/api", (_req, res, next) => {
    res.set("Cache-Control", "no-store");
    next();
  });

  app.get("/api/health", (_req, res) => res.json({ ok: true }));
  app.use(authRoutes, catalogRoutes, practiceRoutes, adminRoutes);
  app.use("/api", (_req, res) => res.status(404).json({ error: "Endpoint tidak ditemukan." }));

  if (serveDist) {
    const distPath = fileURLToPath(new URL("../dist/", import.meta.url));
    if (config.production) {
      const authOrigins = [
        ...new Set(
          [config.supabaseUrl, config.frontendSupabaseUrl]
            .filter(Boolean)
            .map((url) => new URL(url).origin),
        ),
      ];
      const policy = [
        "default-src 'self'",
        "script-src 'self'",
        "style-src 'self' 'unsafe-inline'",
        "img-src 'self' data: https:",
        `connect-src 'self' ${authOrigins.join(" ")}`.trim(),
        "object-src 'none'",
        "base-uri 'self'",
        "frame-ancestors 'none'",
        "form-action 'self'",
      ].join("; ");
      app.use((_req, res, next) => {
        res.set("Content-Security-Policy-Report-Only", policy);
        next();
      });
    }
    app.use(express.static(distPath));
    app.get("/{*path}", (_req, res) => res.sendFile(path.join(distPath, "index.html")));
  }

  app.use((error, _req, res, next) => {
    if (res.headersSent) return next(error);
    if (error.status === 400 || error.status === 413) {
      return res.status(error.status).json({ error: "Permintaan tidak valid." });
    }
    console.error("API request failed", error.code ?? error.name ?? "unknown");
    return res.status(500).json({ error: "Permintaan belum bisa diproses. Coba lagi." });
  });
  return app;
}

export function startApi(options) {
  return new Promise((resolve, reject) => {
    const server = createApp(options).listen(config.port);
    server.once("error", reject);
    server.once("listening", () => {
      const stopScalevWorker = startScalevWorker();
      server.once("close", stopScalevWorker);
      const address = server.address();
      console.log(`API React berjalan di http://localhost:${address.port}`);
      resolve({
        port: address.port,
        close: () =>
          new Promise((done, fail) => server.close((error) => (error ? fail(error) : done()))),
      });
    });
  });
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  startApi().catch((error) => {
    console.error("Gagal menjalankan API", error.message);
    process.exitCode = 1;
  });
}
