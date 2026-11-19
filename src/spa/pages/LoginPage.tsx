import { useEffect, useRef, useState } from "react";
import { useNavigate } from "react-router-dom";
import { Mascot, Wordmark } from "@/spa/components/Brand";
import { supabase } from "@/lib/supabase/client";

export function LoginPage({ callback = false }: { callback?: boolean }) {
  const [email, setEmail] = useState("");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(callback);
  const callbackStarted = useRef(false);
  const navigate = useNavigate();

  useEffect(() => {
    if (!callback || callbackStarted.current) return;
    callbackStarted.current = true;

    async function completeSignIn() {
      try {
        const callbackUrl = new URL(window.location.href);
        const callbackError = callbackUrl.searchParams.get("error_description");
        if (callbackError) throw new Error(callbackError.replaceAll("+", " "));

        const code = callbackUrl.searchParams.get("code");
        if (code) {
          const { error } = await supabase.auth.exchangeCodeForSession(code);
          if (error) throw error;
        } else {
          const fragment = new URLSearchParams(callbackUrl.hash.slice(1));
          const accessToken = fragment.get("access_token");
          const refreshToken = fragment.get("refresh_token");
          if (accessToken && refreshToken) {
            const { error } = await supabase.auth.setSession({
              access_token: accessToken,
              refresh_token: refreshToken,
            });
            if (error) throw error;
          }
        }

        const { data, error } = await supabase.auth.getSession();
        if (error) throw error;
        if (!data.session) throw new Error("Tautan tidak berlaku. Minta tautan masuk yang baru.");

        const response = await fetch("/api/auth/complete", {
          method: "POST",
          headers: { Authorization: `Bearer ${data.session.access_token}` },
        });
        const result = await response.json();
        if (!response.ok) throw new Error(result.error ?? "Akun ini belum mendapat akses aktif.");
        navigate("/dashboard", { replace: true });
      } catch (error) {
        setMessage(
          error instanceof Error
            ? error.message
            : "Login belum berhasil. Coba buka ulang tautan masuk.",
        );
        setBusy(false);
      }
    }

    void completeSignIn();
  }, [callback, navigate]);

  async function sendSignInLink(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setMessage("");
    try {
      const response = await fetch("/api/auth/request-link", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: email.trim().toLowerCase() }),
      });
      const result = await response.json();
      if (!response.ok)
        throw new Error(result.error ?? "Tautan masuk belum bisa dikirim. Coba lagi.");
      const { error } = await supabase.auth.signInWithOtp({
        email: email.trim().toLowerCase(),
        options: {
          emailRedirectTo: `${location.origin}/auth/callback`,
          shouldCreateUser: false,
        },
      });
      if (error) throw error;
      setMessage("Tautan masuk sudah dikirim. Periksa email kamu.");
    } catch (error) {
      setMessage(
        error instanceof Error ? error.message : "Tautan masuk belum bisa dikirim. Coba lagi.",
      );
    } finally {
      setBusy(false);
    }
  }

  return (
    <main id="main" className="grid min-h-screen place-items-center px-5 py-10">
      <section className="card w-full max-w-md p-8">
        <div className="flex items-center justify-between gap-3">
          <Wordmark />
          <Mascot pose="wave" size={80} className="rounded-2xl bg-[#fff0e1] p-2" />
        </div>
        <h1 className="mt-5 text-3xl font-bold">Masuk untuk mulai tryout</h1>
        <p className="mt-3 leading-6 text-muted">
          Tautan masuk dikirim ke email peserta yang sudah terdaftar.
        </p>
        {message && (
          <p role="status" className="mt-5 rounded-xl bg-[#fff0e1] p-3 text-sm">
            {message}
          </p>
        )}
        <form onSubmit={sendSignInLink} className="mt-6 space-y-4">
          <label className="block text-sm font-bold" htmlFor="email">
            Email peserta
            <input
              id="email"
              type="email"
              required
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              className="field"
              autoComplete="email"
            />
          </label>
          <button disabled={busy} className="button-primary w-full">
            {busy ? "Memproses…" : "Kirim tautan masuk"}
          </button>
        </form>
        <p className="mt-4 text-center text-xs text-muted">
          Hanya email whitelist yang bisa masuk.
        </p>
      </section>
    </main>
  );
}
