import type { Config } from "tailwindcss";
export default { content: ["./src/**/*.{ts,tsx}"], theme: { extend: { colors: { paper: "#fffaf4", ink: "#38291f", muted: "#796657", accent: "#a94716", line: "#eadbcd", green: "#39674e" }, borderRadius: { panel: "20px" }, fontFamily: { sans: ["DM Sans", "Segoe UI", "sans-serif"] } } }, plugins: [] } satisfies Config;
