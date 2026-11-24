import { useEffect, useRef, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Wordmark } from "@/spa/components/Brand";
import { completeSession } from "@/lib/auth";
import { supabase } from "@/lib/supabase/client";

const configuredCheckout = import.meta.env.VITE_SCALEV_CHECKOUT_URL?.trim();
const checkoutUrl = URL.canParse(configuredCheckout ?? "") ? new URL(configuredCheckout) : null;
const scalevCheckout = checkoutUrl?.protocol === "https:" ? checkoutUrl.href : null;

export function LoginPage({ callback = false }: { callback?: boolean }) {
  const [email, setEmail] = useState("");
  const [sentEmail, setSentEmail] = useState("");
  const [token, setToken] = useState("");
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

        await completeSession(data.session.access_token);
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

  async function requestCode(address: string) {
    if (busy) return;
    setBusy(true);
    setMessage("");
    try {
      const response = await fetch("/api/auth/request-link", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: address }),
      });
      const result = await response.json();
      if (!response.ok)
        throw new Error(result.error ?? "Kode masuk belum bisa dikirim. Coba lagi.");
      setSentEmail(address);
      setToken("");
      setMessage("Jika email ini memiliki akses aktif, kode masuk akan dikirim.");
    } catch (error) {
      setMessage(
        error instanceof Error ? error.message : "Kode masuk belum bisa dikirim. Coba lagi.",
      );
    } finally {
      setBusy(false);
    }
  }

  async function verifyCode(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy || !sentEmail) return;
    setBusy(true);
    setMessage("");
    try {
      const { data, error } = await supabase.auth.verifyOtp({
        email: sentEmail,
        token: token.trim(),
        type: "email",
      });
      if (error || !data.session) {
        throw new Error("Kode salah atau sudah kedaluwarsa. Periksa kode atau minta kode baru.");
      }
      await completeSession(data.session.access_token);
      navigate("/dashboard", { replace: true });
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "Kode belum bisa diverifikasi.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main id="main" className="grid min-h-screen place-items-center px-5 py-10">
      <section className="card w-full max-w-md p-8">
        <Wordmark />
        <h1 className="mt-5 text-3xl font-bold">Masuk untuk mulai tryout</h1>
        <p className="mt-3 leading-6 text-muted">
          Kode masuk dikirim ke email peserta yang sudah terdaftar.
        </p>
        {message && (
          <p role="status" className="mt-5 rounded-xl bg-[#fff0e1] p-3 text-sm">
            {message}
          </p>
        )}
        {sentEmail ? (
          <form onSubmit={verifyCode} className="mt-6 space-y-4">
            <p className="text-sm text-muted">
              Email tujuan <strong>{sentEmail}</strong>
            </p>
            <label className="block text-sm font-bold" htmlFor="otp">
              Kode OTP
              <input
                id="otp"
                type="text"
                inputMode="numeric"
                autoComplete="one-time-code"
                aria-describedby="otp-email-help"
                pattern="[0-9]+"
                required
                disabled={busy}
                value={token}
                onChange={(event) => setToken(event.target.value)}
                className="field"
              />
            </label>
            <p
              id="otp-email-help"
              className="rounded-xl border border-line bg-paper p-3 text-sm text-muted"
            >
              Kode belum masuk? Cek folder <strong>Spam</strong> atau <strong>Junk</strong> dan cari
              email dari <strong className="break-words">noreply@tryoutsma.my.id</strong>. Jika ada
              beberapa email, gunakan kode dari email terbaru.
            </p>
            <button disabled={busy} className="button-primary w-full">
              {busy ? "Memproses…" : "Verifikasi dan masuk"}
            </button>
            <div className="flex justify-between gap-3 text-sm">
              <button
                type="button"
                disabled={busy}
                onClick={() => {
                  setSentEmail("");
                  setToken("");
                  setMessage("");
                }}
              >
                Ganti email
              </button>
              <button type="button" disabled={busy} onClick={() => void requestCode(sentEmail)}>
                Kirim ulang kode
              </button>
            </div>
          </form>
        ) : (
          <form
            onSubmit={(event) => {
              event.preventDefault();
              void requestCode(email.trim().toLowerCase());
            }}
            className="mt-6 space-y-4"
          >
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
              {busy ? "Memproses…" : "Kirim kode OTP"}
            </button>
          </form>
        )}
        <p className="mt-4 text-center text-xs text-muted">
          Hanya email peserta terdaftar yang bisa masuk.
        </p>
        {!sentEmail && !callback && (
          <div className="mt-6 space-y-3 border-t border-line pt-5 text-center">
            {scalevCheckout && (
              <>
                <p className="text-sm text-muted">Sekali bayar untuk semua program aktif.</p>
                <a href={scalevCheckout} className="button-secondary w-full">
                  Beli Akses Tryout
                </a>
              </>
            )}
            <Link to="/aktivasi" className="text-sm font-semibold text-accent hover:underline">
              Sudah bayar? Lihat petunjuk aktivasi
            </Link>
          </div>
        )}
      </section>
    </main>
  );
}
