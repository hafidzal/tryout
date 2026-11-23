import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { apiFetch } from "@/lib/api";
import type { ExamSet, ExamSetSection } from "@/lib/types";
import { Mascot } from "@/spa/components/Brand";
import { LoadingState } from "@/spa/components/LoadingState";
import { SimulationNotice } from "@/spa/components/SimulationNotice";
import { Shell } from "@/spa/App";

type SetDetails = {
  program: { name: string; code: string };
  examType: { name: string };
  set: ExamSet;
  sections: ExamSetSection[];
};

export function ExamSetPage() {
  const { setId = "" } = useParams();
  const [details, setDetails] = useState<SetDetails | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError("");
    void apiFetch(`/api/catalog/sets/${encodeURIComponent(setId)}`)
      .then(async (response) => {
        const result = await response.json();
        if (!response.ok) throw new Error(result.error ?? "Subtes belum bisa dimuat.");
        if (active) setDetails(result as SetDetails);
      })
      .catch((cause) => {
        if (active) setError(cause instanceof Error ? cause.message : "Subtes belum bisa dimuat.");
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [setId]);

  return (
    <Shell>
      <main id="main" className="shell py-9 md:py-12">
        <Link to="/dashboard" className="text-sm font-semibold text-muted">
          ← Semua program
        </Link>
        {loading ? (
          <LoadingState label="Memuat subtes latihan…" className="card mt-6 min-h-60 p-8" />
        ) : error ? (
          <p role="alert" className="card mt-6 p-6 text-sm text-red-700">
            {error}
          </p>
        ) : details ? (
          <>
            <div className="mt-5 flex flex-wrap gap-2 text-sm text-muted">
              <Link
                className="hover:text-accent"
                to={`/exams/${encodeURIComponent(details.program.code)}`}
              >
                {details.program.name}
              </Link>
              <span>›</span>
              <span>{details.examType.name}</span>
              <span>›</span>
              <span>{details.set.title}</span>
            </div>
            <section className="mt-5 rounded-panel border border-line bg-gradient-to-br from-white to-[#fff0e1] p-6 sm:p-8">
              <div className="flex items-center justify-between gap-4">
                <div className="min-w-0">
                  <h1 className="mt-2 text-3xl font-bold">{details.set.title}</h1>
                  {details.set.description && (
                    <p className="mt-3 max-w-2xl leading-6 text-muted">{details.set.description}</p>
                  )}
                </div>
                <Mascot pose="test" size={144} className="size-20 sm:size-36" />
              </div>
            </section>

            <SimulationNotice />

            {details.sections.length === 0 ? (
              <div className="card mt-7 p-6 text-sm text-muted">
                Belum ada subtes di latihan ini. Tambahkan bagian pada tabel{" "}
                <code>practice_sections</code> dengan <code>exam_set_id</code> yang sesuai.
              </div>
            ) : (
              <section className="mt-8">
                <div className="grid gap-4 md:grid-cols-2">
                  {details.sections.map((section) => (
                    <article key={section.id} className="card flex min-h-48 flex-col p-6">
                      <Mascot
                        pose={
                          section.slug === "verbal"
                            ? "read"
                            : section.slug === "numerik"
                              ? "test"
                              : "think"
                        }
                        size={56}
                        className="rounded-2xl bg-[#fff0e1] p-1"
                      />
                      <h2 className="mt-2 text-xl font-bold">{section.title}</h2>
                      <p className="mt-2 flex-1 text-sm leading-6 text-muted">
                        {section.description}
                      </p>
                      <p className="mt-4 text-xs text-muted">
                        Waktu pengerjaan: {section.recommended_minutes} menit
                      </p>
                      {section.question_count > 0 ? (
                        <Link
                          className="button-primary mt-4"
                          to={`/practice/section/${section.id}`}
                        >
                          Kerjakan tes →
                        </Link>
                      ) : (
                        <p className="mt-4 text-sm font-semibold text-muted">Segera hadir</p>
                      )}
                    </article>
                  ))}
                </div>
              </section>
            )}
          </>
        ) : null}
      </main>
    </Shell>
  );
}
