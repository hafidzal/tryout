import { useEffect, useRef, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { apiFetch } from "@/lib/api";
import { Shell } from "@/spa/App";
import type { OptionKey, PracticeQuestion } from "@/lib/types";
import { Mascot } from "@/spa/components/Brand";
import { LoadingState } from "@/spa/components/LoadingState";
import { QuestionMedia } from "@/spa/components/QuestionMedia";

const letters: OptionKey[] = ["A", "B", "C", "D", "E"];

export function PracticePage() {
  const { slug, sectionId } = useParams();
  const navigate = useNavigate();
  const [questions, setQuestions] = useState<PracticeQuestion[]>([]);
  const [attemptId, setAttemptId] = useState("");
  const [sectionTitle, setSectionTitle] = useState(slug ?? "Subtes");
  const [sectionSlug, setSectionSlug] = useState(slug);
  const [backHref, setBackHref] = useState("/dashboard");
  const [index, setIndex] = useState(0);
  const [answers, setAnswers] = useState<(OptionKey | null)[]>([]);
  const [flags, setFlags] = useState<boolean[]>([]);
  const [seconds, setSeconds] = useState(900);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const [actionError, setActionError] = useState("");

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError("");
    setActionError("");
    setIndex(0);

    async function loadPractice() {
      try {
        const questionsPath = sectionId
          ? `/api/practice/sections/${encodeURIComponent(sectionId)}/questions`
          : `/api/practice/questions/${encodeURIComponent(slug ?? "")}`;
        const questionsResponse = await apiFetch(questionsPath);
        const questionData = await questionsResponse.json();
        if (!questionsResponse.ok) throw new Error(questionData.error ?? "Soal belum bisa dimuat.");

        if (questionData.questions.length === 0) {
          if (!active) return;
          setQuestions([]);
          setAttemptId("");
          setSectionTitle(questionData.section?.title ?? slug ?? "Subtes");
          if (questionData.set?.id) setBackHref(`/exams/sets/${questionData.set.id}`);
          return;
        }

        const startResponse = await apiFetch("/api/practice/start", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(sectionId ? { sectionId } : { sectionSlug: slug }),
        });
        const attemptData = await startResponse.json();
        if (!startResponse.ok) throw new Error(attemptData.error ?? "Latihan belum bisa dimulai.");

        if (!active) return;
        setQuestions(questionData.questions as PracticeQuestion[]);
        setSeconds((questionData.minutes ?? 15) * 60);
        setAttemptId(attemptData.attemptId as string);
        setSectionTitle(questionData.section?.title ?? slug ?? "Subtes");
        setSectionSlug(questionData.section?.slug ?? slug);
        if (questionData.set?.id) setBackHref(`/exams/sets/${questionData.set.id}`);
        setAnswers(Array(questionData.questions.length).fill(null));
        setFlags(Array(questionData.questions.length).fill(false));
      } catch (cause) {
        if (active)
          setError(
            cause instanceof Error ? cause.message : "Terjadi kesalahan saat memuat latihan.",
          );
      } finally {
        if (active) setLoading(false);
      }
    }

    void loadPractice();
    return () => {
      active = false;
    };
  }, [sectionId, slug]);

  useEffect(() => {
    if (seconds <= 0 || loading || error) return;
    const timer = window.setTimeout(() => setSeconds((value) => value - 1), 1000);
    return () => window.clearTimeout(timer);
  }, [seconds, loading, error]);

  const [isSubmitting, setSubmitting] = useState(false);
  const submitting = useRef(false);
  const savingAnswer = useRef(false);
  const question = questions[index];
  const passageEnd =
    sectionSlug === "english" || sectionSlug === "bahasa-inggris"
      ? (question?.question_text.lastIndexOf("\n\n") ?? -1)
      : -1;
  const isLastQuestion = index === questions.length - 1;

  async function saveAnswer(selected: OptionKey | null, isFlagged = flags[index]) {
    if (!attemptId || !question || submitting.current || savingAnswer.current) return;
    savingAnswer.current = true;
    setSaving(true);
    setActionError("");
    try {
      const response = await apiFetch("/api/practice/answer", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          attemptId,
          questionId: question.id,
          selectedOption: selected,
          isFlagged,
        }),
      });
      if (!response.ok) {
        const result = await response.json();
        throw new Error(result.error ?? "Jawaban belum tersimpan.");
      }
      setAnswers((previous) =>
        previous.map((answer, item) => (item === index ? selected : answer)),
      );
      setFlags((previous) => previous.map((flag, item) => (item === index ? isFlagged : flag)));
    } catch (cause) {
      setActionError(cause instanceof Error ? cause.message : "Jawaban belum tersimpan.");
    } finally {
      savingAnswer.current = false;
      setSaving(false);
    }
  }

  async function finish() {
    if (!attemptId || submitting.current || savingAnswer.current) return;
    submitting.current = true;
    setSubmitting(true);
    setActionError("");
    try {
      const response = await apiFetch("/api/practice/submit", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ attemptId }),
      });
      if (!response.ok) {
        const result = await response.json();
        throw new Error(result.error ?? "Hasil latihan belum bisa disimpan.");
      }
      navigate(`/review/${attemptId}`);
    } catch (cause) {
      setActionError(cause instanceof Error ? cause.message : "Hasil latihan belum bisa disimpan.");
    } finally {
      submitting.current = false;
      setSubmitting(false);
    }
  }

  return (
    <Shell>
      <main className="shell py-8">
        <Link to={backHref} className="text-sm font-semibold text-muted">
          ← Kembali
        </Link>
        {loading ? (
          <LoadingState
            label="Mengambil soal dan menyiapkan sesi latihan…"
            className="card mt-6 min-h-[500px] p-8"
          />
        ) : error ? (
          <div role="alert" className="card mt-6 p-8 text-sm text-red-700">
            {error}
          </div>
        ) : !question ? (
          <div className="card mt-6 p-8">
            <h1 className="text-xl font-bold">Belum ada soal di {sectionTitle}.</h1>
            <p className="mt-2 text-sm text-muted">
              Tambahkan soal dengan <code>section_id</code> yang sesuai di Supabase.
            </p>
          </div>
        ) : (
          <>
            <div className="my-6 flex items-center justify-between gap-3">
              <div className="flex min-w-0 items-center gap-3">
                <Mascot pose="test" size={52} className="rounded-xl bg-[#fff0e1] p-1" />
                <h1 className="text-xl font-bold">{sectionTitle}</h1>
              </div>
              <span className="card px-4 py-2 text-accent">
                ◷ {Math.floor(seconds / 60)}:{String(seconds % 60).padStart(2, "0")}
              </span>
            </div>
            <div className="grid gap-5 lg:grid-cols-[1fr_280px]">
              <section className="card p-6 sm:p-8">
                <div className="flex justify-between text-sm font-bold text-muted">
                  <span>
                    Soal {index + 1} dari {questions.length}
                  </span>
                  <button
                    disabled={saving || isSubmitting}
                    className="text-accent"
                    onClick={() => void saveAnswer(answers[index], !flags[index])}
                  >
                    {flags[index] ? "⚑ Ditandai ragu-ragu" : "Tandai ragu-ragu"}
                  </button>
                </div>
                <div className="mt-8 h-1 rounded bg-[#f1e9e1]">
                  <div
                    className="h-1 rounded bg-accent"
                    style={{ width: `${((index + 1) / questions.length) * 100}%` }}
                  />
                </div>
                {passageEnd >= 0 && (
                  <div className="mt-6 whitespace-pre-line rounded-xl border border-line bg-paper p-4 text-base leading-7">
                    {question.question_text.slice(0, passageEnd)}
                  </div>
                )}
                <h2 className="mt-6 whitespace-pre-line text-xl font-bold leading-relaxed sm:text-2xl">
                  {passageEnd >= 0
                    ? question.question_text.slice(passageEnd + 2)
                    : question.question_text}
                </h2>
                {question.question_image_url && <QuestionMedia url={question.question_image_url} />}
                <div className="mt-6 grid gap-3" role="radiogroup">
                  {letters.map((letter) => {
                    const text = question[
                      `option_${letter.toLowerCase()}` as keyof PracticeQuestion
                    ] as string;
                    if (!text.trim()) return null;
                    return (
                      <button
                        key={letter}
                        role="radio"
                        disabled={saving || isSubmitting}
                        aria-checked={answers[index] === letter}
                        className={`option ${answers[index] === letter ? "option-selected" : ""}`}
                        onClick={() => void saveAnswer(letter)}
                      >
                        <span className="grid size-8 shrink-0 place-items-center rounded-lg border border-line font-bold">
                          {letter}
                        </span>
                        <span className="whitespace-pre-line text-left">{text}</span>
                      </button>
                    );
                  })}
                </div>
                <div className="mt-8 flex justify-between">
                  <button
                    className="button-secondary"
                    disabled={!index || saving || isSubmitting}
                    onClick={() => setIndex((value) => value - 1)}
                  >
                    ← Sebelumnya
                  </button>
                  {isLastQuestion ? (
                    <button
                      className="button-primary"
                      disabled={!attemptId || saving || isSubmitting}
                      onClick={finish}
                    >
                      {isSubmitting ? "Menyimpan hasil…" : "Selesai dan lihat pembahasan"}
                    </button>
                  ) : (
                    <button
                      className="button-primary"
                      disabled={saving || isSubmitting}
                      onClick={() => setIndex((value) => Math.min(questions.length - 1, value + 1))}
                    >
                      Soal berikutnya →
                    </button>
                  )}
                </div>
              </section>
              <aside className="card h-fit p-5">
                <b>{questions.length} soal</b>
                <p className="mt-1 text-xs text-muted">
                  {answers.filter(Boolean).length} dijawab
                  {saving ? " · Menyimpan…" : ""}
                </p>
                <div className="mt-5 grid grid-cols-5 gap-2">
                  {questions.map((_, item) => (
                    <button
                      key={item}
                      disabled={saving || isSubmitting}
                      className={`number-button ${index === item ? "number-current" : ""} ${answers[item] ? "number-answered" : ""}`}
                      onClick={() => setIndex(item)}
                    >
                      {item + 1}
                    </button>
                  ))}
                </div>
                {!isLastQuestion && (
                  <button
                    disabled={!attemptId || saving || isSubmitting}
                    className="mt-6 w-full rounded-xl bg-ink p-3 text-sm font-bold text-white disabled:opacity-40"
                    onClick={finish}
                  >
                    Selesai dan lihat pembahasan
                  </button>
                )}
                {actionError && (
                  <p role="alert" className="mt-3 text-sm text-red-700">
                    {actionError}
                  </p>
                )}
              </aside>
            </div>
          </>
        )}
      </main>
    </Shell>
  );
}
