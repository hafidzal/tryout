import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { apiFetch } from "@/lib/api";
import { Shell } from "@/spa/App";
import type { ReviewQuestion } from "@/lib/types";
import { Mascot } from "@/spa/components/Brand";
import { LoadingState } from "@/spa/components/LoadingState";

export function ReviewPage() {
  const { attemptId = "" } = useParams();
  const [rows, setRows] = useState<ReviewQuestion[]>([]);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;
    void apiFetch(`/api/practice/review/${attemptId}`)
      .then(async (response) => {
        const result = await response.json();
        if (!response.ok) throw new Error(result.error ?? "Pembahasan belum tersedia.");
        if (active) setRows(result.questions as ReviewQuestion[]);
      })
      .catch((cause) => {
        if (active) setError(cause instanceof Error ? cause.message : "Pembahasan belum tersedia.");
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [attemptId]);

  const correct = rows.filter(
    (question) =>
      question.correct_option !== null && question.selected_option === question.correct_option,
  ).length;
  const score = rows.length ? Math.round((correct / rows.length) * 100) : 0;

  return (
    <Shell>
      <main className="shell py-9">
        <section className="rounded-panel border border-[#efcfaf] bg-gradient-to-br from-[#fff1e1] to-[#fde3c5] p-8">
          <Mascot pose="cheer" size={96} className="float-right ml-3 size-16 sm:size-24" />
          <h1 className="text-3xl font-bold">Hasil tryout</h1>
          <p className="mt-3 text-muted">Lihat jawaban dan pembahasan untuk belajar lagi.</p>
          <div className="mt-7 flex gap-8">
            <Stat value={String(score)} label="Skor" />
            <Stat value={`${correct}/${rows.length}`} label="Benar" />
            <Stat value={`${score}%`} label="Ketepatan" />
          </div>
          <Link className="button-primary mt-7" to="/dashboard">
            Kembali ke beranda
          </Link>
        </section>
        <section className="mt-10">
          <h2 className="text-2xl font-bold">Pembahasan</h2>
          {loading && (
            <LoadingState label="Memuat hasil dan pembahasan…" className="card mt-5 min-h-32 p-6" />
          )}
          {error && (
            <p role="alert" className="mt-4 text-red-700">
              {error}
            </p>
          )}
          <div className="mt-5 space-y-3">
            {rows.map((question, index) => (
              <details key={question.id} open={!index} className="card p-5">
                <summary className="cursor-pointer font-bold">
                  Soal {index + 1}
                  <span className="float-right text-xs">
                    {question.correct_option === null
                      ? "Kunci belum tersedia"
                      : question.selected_option === question.correct_option
                        ? "Jawaban tepat"
                        : "Coba lagi"}
                  </span>
                </summary>
                <p className="mt-4 whitespace-pre-line">{question.question_text}</p>
                {question.question_image_url && (
                  <img
                    src={question.question_image_url}
                    alt="Ilustrasi soal"
                    className="mt-4 h-auto max-w-full rounded-xl border border-line"
                  />
                )}
                <p className="mt-3 text-sm text-muted">
                  Jawabanmu: {question.selected_option ?? "Belum dijawab"} · Kunci:{" "}
                  {question.correct_option ?? "Belum tersedia"}
                </p>
                <p className="mt-3 border-l-4 border-accent pl-3 text-sm leading-6 text-muted">
                  {question.explanation}
                </p>
              </details>
            ))}
          </div>
        </section>
      </main>
    </Shell>
  );
}

function Stat({ value, label }: { value: string; label: string }) {
  return (
    <div>
      <b className="block text-2xl text-accent">{value}</b>
      <span className="text-xs text-muted">{label}</span>
    </div>
  );
}
