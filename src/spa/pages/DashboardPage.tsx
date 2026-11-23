import { useEffect, useState, type ComponentProps } from "react";
import { Link } from "react-router-dom";
import { apiFetch } from "@/lib/api";
import type { ExamProgram, ExamProgramCatalog } from "@/lib/types";
import { Mascot, SchoolMark } from "@/spa/components/Brand";
import { LoadingState } from "@/spa/components/LoadingState";
import { SimulationNotice } from "@/spa/components/SimulationNotice";
import { Shell, useAuth } from "@/spa/App";

const schoolMarks = new Map<string, ComponentProps<typeof SchoolMark>["school"]>([
  ["tes-kemala", "kemala"],
  ["tes-taruna", "taruna"],
  ["tes-pradita", "pradita"],
]);

export function DashboardPage() {
  const [programs, setPrograms] = useState<ExamProgram[]>([]);
  const [selectedCode, setSelectedCode] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const { user } = useAuth();
  const selected = programs.find((program) => program.code === selectedCode) ?? programs[0];

  useEffect(() => {
    const request = new AbortController();
    setLoading(true);
    setError("");
    void apiFetch("/api/catalog/programs", { signal: request.signal })
      .then(async (response) => {
        const result = await response.json();
        if (!response.ok) throw new Error(result.error ?? "Daftar program belum bisa dimuat.");
        if (!request.signal.aborted) setPrograms(result.programs as ExamProgram[]);
      })
      .catch((cause) => {
        if (!request.signal.aborted)
          setError(cause instanceof Error ? cause.message : "Daftar program belum bisa dimuat.");
      })
      .finally(() => {
        if (!request.signal.aborted) setLoading(false);
      });
    return () => request.abort();
  }, [user]);

  return (
    <Shell>
      <main id="main" className="shell py-6 sm:py-9">
        <section className="flex items-center justify-between gap-3 rounded-panel border border-line bg-gradient-to-br from-white to-[#ffe9d5] p-5 sm:px-7 sm:py-5">
          <div className="min-w-0">
            <h1 className="text-2xl font-extrabold tracking-tight sm:text-4xl">
              Tryout <span className="text-accent">SMA Unggulan</span>
            </h1>
            <p className="mt-2 max-w-md text-sm leading-6 text-muted sm:text-base">
              Pilih sekolah tujuan dan mulai simulasi tes seleksi.
            </p>
            <a
              href="#program-tryout"
              className="mt-3 inline-flex min-h-10 items-center gap-2 rounded-xl bg-accent px-4 text-sm font-bold text-white transition hover:bg-[#873610]"
            >
              Pilih program <span aria-hidden="true">↓</span>
            </a>
          </div>
          <div
            aria-hidden="true"
            className="relative h-20 w-24 shrink-0 self-end sm:h-28 sm:w-44 sm:self-center"
          >
            <SchoolMark
              school="kemala"
              size={64}
              className="absolute left-0 top-0 size-9 rotate-[-10deg] sm:size-16"
            />
            <Mascot
              pose="wave"
              size={112}
              className="absolute bottom-0 left-1/2 size-[68px] -translate-x-1/2 sm:size-28"
            />
            <SchoolMark
              school="taruna"
              size={58}
              className="absolute bottom-0 right-0 size-8 rotate-[10deg] sm:size-14"
            />
          </div>
        </section>

        <section
          id="program-tryout"
          aria-labelledby="program-title"
          className="mt-7 scroll-mt-24 sm:mt-9"
        >
          <h2 id="program-title" className="text-xl font-bold sm:text-2xl">
            Program Tryout SMA Unggulan
          </h2>
          {loading ? (
            <LoadingState label="Memuat program tryout…" className="card mt-4 min-h-36 p-5" />
          ) : error ? (
            <p role="alert" className="card mt-4 p-5 text-sm text-red-700">
              {error}
            </p>
          ) : !selected ? (
            <p className="card mt-4 p-5 text-sm text-muted">
              Belum ada program tryout yang tersedia.
            </p>
          ) : (
            <div className="mt-4 grid items-start gap-4 md:grid-cols-[minmax(13rem,1fr)_minmax(0,2.3fr)]">
              <div
                role="group"
                aria-label="Pilih sekolah tujuan"
                className="grid gap-2 sm:grid-cols-2 md:grid-cols-1"
              >
                {programs.map((program) => {
                  const school = schoolMarks.get(program.code);
                  return (
                    <button
                      key={program.id}
                      type="button"
                      aria-pressed={program.code === selected.code}
                      aria-controls="paket-tryout"
                      onClick={() => setSelectedCode(program.code)}
                      className="group flex min-w-0 items-center gap-3 rounded-2xl border border-line bg-white p-2.5 text-left text-sm font-bold transition hover:border-accent aria-pressed:border-accent aria-pressed:bg-[#fff0e1]"
                    >
                      {school ? (
                        <SchoolMark
                          school={school}
                          size={44}
                          className="rounded-xl bg-[#fff0e1] p-1"
                        />
                      ) : (
                        <Mascot pose="think" size={44} className="rounded-xl bg-[#fff0e1] p-1" />
                      )}
                      <span className="min-w-0 flex-1">{program.name}</span>
                      <span aria-hidden="true" className="text-lg text-accent">
                        ›
                      </span>
                    </button>
                  );
                })}
              </div>
              <div id="paket-tryout">
                <ProgramPackages key={selected.code} program={selected} />
              </div>
            </div>
          )}
        </section>

        <section id="riwayat" className="mt-9 scroll-mt-24">
          <h2 className="text-xl font-bold sm:text-2xl">Riwayat tryout</h2>
          <TryoutHistory key={user?.id} />
        </section>
        <SimulationNotice />
      </main>
    </Shell>
  );
}

type TryoutResult = {
  id: string;
  title: string;
  program: string;
  score: number;
  totalCorrect: number;
  totalQuestions: number;
  sections: {
    attemptId: string;
    title: string;
    score: number;
    totalCorrect: number;
    totalQuestions: number;
  }[];
};

function TryoutHistory() {
  const [history, setHistory] = useState<TryoutResult[] | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    const request = new AbortController();
    void apiFetch("/api/practice/history", { signal: request.signal })
      .then(async (response) => {
        if (!response.ok) throw new Error("Riwayat tryout belum bisa dimuat.");
        const result = await response.json();
        if (!request.signal.aborted) setHistory(result.history);
      })
      .catch(() => {
        if (!request.signal.aborted) setError("Riwayat tryout belum bisa dimuat.");
      });
    return () => request.abort();
  }, []);

  if (error)
    return (
      <p role="alert" className="card mt-4 p-5 text-sm text-red-700">
        {error}
      </p>
    );
  if (!history)
    return <LoadingState label="Memuat riwayat tryout…" className="card mt-4 min-h-24" />;
  if (!history.length)
    return (
      <p className="card mt-4 p-5 text-sm text-muted">
        Selesaikan semua subtes dalam satu paket untuk melihat nilai keseluruhan.
      </p>
    );

  return (
    <ul className="mt-4 grid gap-4 sm:grid-cols-2">
      {history.map((result) => (
        <li key={result.id} className="card min-w-0 p-5">
          <p className="text-xs font-semibold text-muted">{result.program}</p>
          <h3 className="mt-1 font-bold">{result.title}</h3>
          <p className="mt-3 text-sm text-muted">
            Nilai keseluruhan <strong className="text-lg text-accent">{result.score}/100</strong>
            {" · "}
            {result.totalCorrect}/{result.totalQuestions} benar
          </p>
          <ul className="mt-3 divide-y divide-line border-t border-line">
            {result.sections.map((section) => (
              <li key={section.attemptId} className="py-2">
                <Link
                  to={`/review/${section.attemptId}`}
                  className="flex flex-wrap items-baseline justify-between gap-x-3 text-sm hover:underline"
                >
                  <span className="font-semibold text-accent">{section.title}</span>
                  <span className="text-muted">
                    {section.score}/100 · {section.totalCorrect}/{section.totalQuestions} benar
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        </li>
      ))}
    </ul>
  );
}

function ProgramPackages({ program }: { program: ExamProgram }) {
  const [catalog, setCatalog] = useState<ExamProgramCatalog | null>(null);
  const [error, setError] = useState("");
  const catalogPath = `/exams/${encodeURIComponent(program.code)}`;

  useEffect(() => {
    const request = new AbortController();
    void apiFetch(`/api/catalog/programs/${encodeURIComponent(program.code)}`, {
      signal: request.signal,
    })
      .then(async (response) => {
        const result = await response.json();
        if (!response.ok) throw new Error(result.error ?? "Paket tryout belum bisa dimuat.");
        if (!request.signal.aborted) setCatalog(result as ExamProgramCatalog);
      })
      .catch((cause) => {
        if (!request.signal.aborted)
          setError(cause instanceof Error ? cause.message : "Paket tryout belum bisa dimuat.");
      });
    return () => request.abort();
  }, [program.code]);

  return (
    <section className="card p-4 sm:p-5" aria-label={`Paket ${program.name}`}>
      <div className="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
        <h3 className="text-lg font-bold">Paket tersedia</h3>
        <Link className="rounded text-sm font-bold text-accent hover:underline" to={catalogPath}>
          Buka katalog <span aria-hidden="true">↗</span>
        </Link>
      </div>
      {error ? (
        <p role="alert" className="mt-4 text-sm text-red-700">
          {error}
        </p>
      ) : !catalog ? (
        <LoadingState label="Memuat paket tryout…" className="mt-3 min-h-24" />
      ) : !catalog.types.some((type) => type.sets.length > 0) ? (
        <p className="mt-4 text-sm text-muted">Belum ada paket tryout aktif untuk program ini.</p>
      ) : (
        <div className="mt-4 space-y-5">
          {catalog.types
            .filter((type) => type.sets.length > 0)
            .map((type) => (
              <div key={type.id}>
                <h4 className="mb-2 text-sm font-bold text-muted">{type.name}</h4>
                <ul className="grid gap-2 sm:grid-cols-2">
                  {type.sets.map((set) => (
                    <li key={set.id}>
                      <Link
                        to={`/exams/sets/${set.id}`}
                        className="group flex h-full items-center gap-3 rounded-xl border border-line bg-paper p-3 transition hover:border-accent hover:bg-[#fff0e1] motion-safe:hover:-translate-y-0.5"
                      >
                        <Mascot pose="test" size={36} className="rounded-lg bg-white p-0.5" />
                        <span className="min-w-0 flex-1">
                          <span className="block text-sm font-bold">{set.title}</span>
                          <span className="mt-0.5 block text-xs font-bold text-accent">
                            Kerjakan tes
                          </span>
                        </span>
                        <span
                          aria-hidden="true"
                          className="text-accent transition-transform motion-safe:group-hover:translate-x-1"
                        >
                          →
                        </span>
                      </Link>
                    </li>
                  ))}
                </ul>
              </div>
            ))}
        </div>
      )}
    </section>
  );
}
