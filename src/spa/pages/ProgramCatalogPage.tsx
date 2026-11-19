import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { apiFetch } from "@/lib/api";
import type { ExamProgramCatalog } from "@/lib/types";
import { Mascot } from "@/spa/components/Brand";
import { LoadingState } from "@/spa/components/LoadingState";
import { Shell } from "@/spa/App";

export function ProgramCatalogPage() {
  const { programCode = "" } = useParams();
  const [catalog, setCatalog] = useState<ExamProgramCatalog | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError("");
    void apiFetch(`/api/catalog/programs/${encodeURIComponent(programCode)}`)
      .then(async (response) => {
        const result = await response.json();
        if (!response.ok) throw new Error(result.error ?? "Latihan program ini belum bisa dimuat.");
        if (active) setCatalog(result as ExamProgramCatalog);
      })
      .catch((cause) => {
        if (active)
          setError(
            cause instanceof Error ? cause.message : "Latihan program ini belum bisa dimuat.",
          );
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [programCode]);

  return (
    <Shell>
      <main id="main" className="shell py-9 md:py-12">
        <Link to="/dashboard" className="text-sm font-semibold text-muted">
          ← Semua program
        </Link>
        {loading ? (
          <LoadingState
            label="Memuat jenis tes dan daftar latihan…"
            className="card mt-6 min-h-60 p-8"
          />
        ) : error ? (
          <p role="alert" className="card mt-6 p-6 text-sm text-red-700">
            {error}
          </p>
        ) : catalog ? (
          <>
            <section className="mt-6 rounded-panel border border-line bg-gradient-to-br from-white to-[#fff0e1] p-6 sm:p-8">
              <div className="flex items-center justify-between gap-4">
                <div className="min-w-0">
                  <h1 className="mt-2 text-3xl font-bold">{catalog.program.name}</h1>
                  {catalog.program.description && (
                    <p className="mt-3 max-w-2xl leading-6 text-muted">
                      {catalog.program.description}
                    </p>
                  )}
                </div>
                <Mascot pose="read" size={144} className="size-20 sm:size-36" />
              </div>
            </section>

            {catalog.types.length === 0 ? (
              <div className="card mt-7 p-6 text-sm text-muted">
                Belum ada jenis tes aktif untuk program ini.
              </div>
            ) : (
              <div className="mt-9 space-y-9">
                {catalog.types.map((type) => (
                  <section key={type.id}>
                    <div className="flex flex-wrap items-end justify-between gap-3">
                      <div>
                        <p className="eyebrow">Jenis tes</p>
                        <h2 className="mt-1 text-2xl font-bold">{type.name}</h2>
                      </div>
                      {type.description && (
                        <p className="max-w-xl text-sm leading-6 text-muted">{type.description}</p>
                      )}
                    </div>
                    {type.sets.length === 0 ? (
                      <div className="card mt-4 p-5 text-sm text-muted">
                        Belum ada latihan aktif untuk {type.name}.
                      </div>
                    ) : (
                      <div className="mt-4 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                        {type.sets.map((set) => (
                          <article key={set.id} className="card flex min-h-44 flex-col p-5">
                            <div className="flex items-center gap-3">
                              <Mascot
                                pose="test"
                                size={44}
                                className="rounded-xl bg-[#fff0e1] p-1"
                              />
                              <h3 className="text-lg font-bold">{set.title}</h3>
                            </div>
                            <p className="mt-2 flex-1 text-sm leading-6 text-muted">
                              {set.description || `Pilih tes yang tersedia dalam ${set.title}.`}
                            </p>
                            <Link className="button-primary mt-4" to={`/exams/sets/${set.id}`}>
                              Kerjakan tes →
                            </Link>
                          </article>
                        ))}
                      </div>
                    )}
                  </section>
                ))}
              </div>
            )}
          </>
        ) : null}
      </main>
    </Shell>
  );
}
