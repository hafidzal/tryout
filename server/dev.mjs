import { createServer as createViteServer } from "vite";
import { startApi } from "./index.mjs";

let api;
let vite;
try {
  api = await startApi({ serveDist: false });
  vite = await createViteServer({
    server: { host: "0.0.0.0", port: 3000, proxy: { "/api": `http://localhost:${api.port}` } },
  });
  await vite.listen();
  vite.printUrls();
} catch (error) {
  await vite?.close();
  await api?.close();
  console.error("Gagal menjalankan aplikasi:", error instanceof Error ? error.message : error);
  process.exitCode = 1;
}

if (api && vite) {
  let closing = false;
  const close = async () => {
    if (closing) return;
    closing = true;
    await vite.close();
    await api.close();
  };
  process.once("SIGINT", close);
  process.once("SIGTERM", close);
}
