import { apiFetch } from "@/lib/api";
import { Mascot } from "@/spa/components/Brand";
import { useState } from "react";
import { Shell } from "@/spa/App";
export function AdminPage() {
  const [type, setType] = useState("participants"),
    [file, setFile] = useState<File | null>(null),
    [message, setMessage] = useState("");
  async function upload() {
    if (!file) return setMessage("Pilih berkas CSV.");
    const data = new FormData();
    data.set("kind", type);
    data.set("file", file);
    const r = await apiFetch("/api/admin/import", { method: "POST", body: data });
    const result = await r.json();
    setMessage(result.message ?? result.error);
  }
  return (
    <Shell>
      <main className="shell py-10">
        <div className="flex items-center gap-4">
          <Mascot pose="think" size={60} className="rounded-xl bg-[#fff0e1] p-1" />
          <h1 className="text-3xl font-bold">Impor data tryout</h1>
        </div>
        <section className="card mt-8 max-w-2xl p-6">
          <label className="text-sm font-bold">
            Jenis data
            <select className="field" value={type} onChange={(e) => setType(e.target.value)}>
              <option value="participants">Peserta</option>
              <option value="questions">Soal</option>
            </select>
          </label>
          <label className="mt-5 block text-sm font-bold">
            CSV
            <input
              className="field"
              type="file"
              accept=".csv"
              onChange={(e) => setFile(e.target.files?.[0] ?? null)}
            />
          </label>
          <button className="button-primary mt-5" onClick={upload}>
            Impor data
          </button>
          {message && (
            <p className="mt-4 text-sm" role="status">
              {message}
            </p>
          )}
        </section>
      </main>
    </Shell>
  );
}
