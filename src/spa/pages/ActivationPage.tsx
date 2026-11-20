import { Link } from "react-router-dom";
import { Mascot, Wordmark } from "@/spa/components/Brand";

export function ActivationPage() {
  return (
    <main id="main" className="grid min-h-screen place-items-center px-5 py-10">
      <section className="card w-full max-w-md p-8">
        <div className="flex items-center justify-between gap-3">
          <Wordmark />
          <Mascot pose="read" size={80} className="rounded-2xl bg-[#fff0e1] p-2" />
        </div>
        <h1 className="mt-5 text-3xl font-bold">Petunjuk aktivasi</h1>
        <p className="mt-3 leading-6 text-muted">
          Setelah pembayaran lunas di Scalev, akses untuk email peserta akan diaktifkan otomatis.
          Proses ini bisa memerlukan beberapa saat.
        </p>
        <ol className="mt-4 list-decimal space-y-2 pl-5 text-sm leading-6 text-muted">
          <li>Buka halaman login setelah akses diaktifkan.</li>
          <li>Masukkan email peserta yang digunakan saat checkout.</li>
          <li>Ambil kode OTP dari email dan masukkan kodenya untuk mulai tryout.</li>
        </ol>
        <p className="mt-4 rounded-xl bg-[#fff0e1] p-3 text-sm leading-6">
          Jika email belum mendapat akses, periksa status pembayaran di Scalev, simpan bukti
          pembayaran, lalu coba masuk lagi setelah beberapa saat.
        </p>
        <Link to="/login" className="button-primary mt-6 w-full">
          Masuk ke Tryout
        </Link>
      </section>
    </main>
  );
}
