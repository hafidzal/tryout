import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { completeSession } from "@/lib/auth";
import { createPasswordClient, supabase } from "@/lib/supabase/client";
import { Wordmark } from "@/spa/components/Brand";

export function AdminLoginPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const navigate = useNavigate();

  async function signIn(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    try {
      const { data, error } = await createPasswordClient().auth.signInWithPassword({
        email: email.trim().toLowerCase(),
        password,
      });
      if (error || !data.session) throw new Error("Email atau password admin tidak valid.");

      await completeSession(data.session.access_token, true);
      const { error: sessionError } = await supabase.auth.setSession({
        access_token: data.session.access_token,
        refresh_token: data.session.refresh_token,
      });
      if (sessionError) throw new Error("Sesi belum bisa disimpan. Coba lagi.");
      navigate("/dashboard", { replace: true });
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "Login admin gagal. Coba lagi.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main id="main" className="grid min-h-screen place-items-center px-5 py-10">
      <section className="card w-full max-w-md p-8">
        <Wordmark />
        <h1 className="mt-5 text-3xl font-bold">Masuk sebagai admin</h1>
        {error && (
          <p role="alert" className="mt-4 text-sm text-red-700">
            {error}
          </p>
        )}
        <form onSubmit={signIn} className="mt-6 space-y-4">
          <label className="block text-sm font-bold" htmlFor="admin-email">
            Email admin
            <input
              id="admin-email"
              type="email"
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              autoComplete="username"
              required
              className="field"
            />
          </label>
          <label className="block text-sm font-bold" htmlFor="admin-password">
            Password
            <input
              id="admin-password"
              type="password"
              value={password}
              onChange={(event) => setPassword(event.target.value)}
              autoComplete="current-password"
              required
              className="field"
            />
          </label>
          <button disabled={busy} className="button-primary w-full">
            {busy ? "Memproses…" : "Masuk dengan password"}
          </button>
        </form>
        <Link to="/login" className="mt-5 block text-center text-sm font-semibold text-accent">
          Kembali ke login peserta
        </Link>
      </section>
    </main>
  );
}
