import { Router } from "express";
import { z } from "zod";
import { admin } from "../config/supabase.mjs";
import { requireIdentity } from "../middleware/identity.mjs";

export const router = Router();

const sectionSchema = z.object({ sectionSlug: z.enum(["verbal", "kemampuan", "numerik"]) }),
  attemptSchema = z.object({ attemptId: z.string().uuid() }),
  startAttemptSchema = z.union([
    z.object({ sectionId: z.string().uuid() }),
    z.object({ sectionSlug: z.enum(["verbal", "kemampuan", "numerik"]) }),
  ]);

async function getActiveExamSection(sectionId) {
  const { data: section, error: sectionError } = await admin
    .from("practice_sections")
    .select("id,slug,title,description,recommended_minutes,exam_set_id")
    .eq("id", sectionId)
    .maybeSingle();
  if (sectionError) throw sectionError;
  if (!section?.exam_set_id) return null;

  const { data: set, error: setError } = await admin
    .from("exam_sets")
    .select("id,exam_type_id,set_number,code,title,description,sort_order,is_active")
    .eq("id", section.exam_set_id)
    .maybeSingle();
  if (setError) throw setError;
  if (!set?.is_active) return null;

  const { data: examType, error: typeError } = await admin
    .from("exam_types")
    .select("id,program_id,name,is_active")
    .eq("id", set.exam_type_id)
    .maybeSingle();
  if (typeError) throw typeError;
  if (!examType?.is_active) return null;

  const { data: program, error: programError } = await admin
    .from("exam_programs")
    .select("id,code,name,is_active")
    .eq("id", examType.program_id)
    .maybeSingle();
  if (programError) throw programError;
  if (!program?.is_active) return null;

  return { section, set, examType, program };
}

async function loadSectionQuestions(sectionId) {
  const pageSize = 500;
  const questions = [];

  for (let offset = 0; ; offset += pageSize) {
    const { data, error } = await admin
      .from("questions")
      .select("id,question_text,question_image_url,option_a,option_b,option_c,option_d,option_e")
      .eq("section_id", sectionId)
      .order("created_at")
      .order("id")
      .range(offset, offset + pageSize - 1);

    if (error) return { error };
    questions.push(...data);
    if (data.length < pageSize) return { data: questions };
  }
}

router.get("/api/practice/history", requireIdentity, async (req, res) => {
  const packages = new Map();
  const pageSize = 200;

  for (let offset = 0; ; offset += pageSize) {
    const { data, error } = await admin
      .from("practice_attempts")
      .select(
        `
        id, section_id, completed_at, total_correct, total_questions,
        section:practice_sections!inner(
          exam_set:exam_sets!inner(
            id, title, sections:practice_sections(id, title, order_index),
            exam_type:exam_types(program:exam_programs(name))
          )
        )
      `,
      )
      .eq("participant_id", req.participant.id)
      .eq("status", "completed")
      .not("completed_at", "is", null)
      .gt("total_questions", 0)
      .order("completed_at", { ascending: false })
      .order("id", { ascending: false })
      .range(offset, offset + pageSize - 1);
    if (error) throw error;

    for (const attempt of data) {
      const set = attempt.section.exam_set;
      if (!packages.has(set.id)) packages.set(set.id, { set, attempts: new Map() });
      const { attempts } = packages.get(set.id);
      if (!attempts.has(attempt.section_id)) attempts.set(attempt.section_id, attempt);
    }
    if (data.length < pageSize) break;
  }

  const history = [];
  for (const { set, attempts } of packages.values()) {
    if (!set.sections.length || !set.sections.every((section) => attempts.has(section.id))) {
      continue;
    }

    let totalCorrect = 0;
    let totalQuestions = 0;
    let completedAt = "";
    const sections = set.sections
      .sort((first, second) => first.order_index - second.order_index)
      .map((section) => {
        const attempt = attempts.get(section.id);
        totalCorrect += attempt.total_correct;
        totalQuestions += attempt.total_questions;
        if (attempt.completed_at > completedAt) completedAt = attempt.completed_at;
        return {
          attemptId: attempt.id,
          title: section.title,
          totalCorrect: attempt.total_correct,
          totalQuestions: attempt.total_questions,
          score: Math.round((attempt.total_correct * 100) / attempt.total_questions),
        };
      });

    history.push({
      id: set.id,
      title: set.title,
      program: set.exam_type.program.name,
      completedAt,
      totalCorrect,
      totalQuestions,
      score: Math.round((totalCorrect * 100) / totalQuestions),
      sections,
    });
  }

  history.sort((first, second) => second.completedAt.localeCompare(first.completedAt));
  res.json({ history });
});

router.get("/api/practice/sections", requireIdentity, async (_req, res) => {
  const { data, error } = await admin
    .from("practice_sections")
    .select("id,slug,title,description,recommended_minutes")
    .is("exam_set_id", null)
    .order("order_index");
  if (error) return res.status(500).json({ error: error.message });
  res.json({ sections: data });
});
router.get("/api/practice/sections/:sectionId/questions", requireIdentity, async (req, res) => {
  if (!z.string().uuid().safeParse(req.params.sectionId).success)
    return res.status(400).json({ error: "ID subtes tidak valid." });
  try {
    const context = await getActiveExamSection(req.params.sectionId);
    if (!context)
      return res.status(404).json({ error: "Subtes tidak ditemukan atau belum aktif." });
    const { data: questions, error } = await loadSectionQuestions(context.section.id);
    if (error) return res.status(500).json({ error: "Soal belum bisa dimuat." });
    res.json({
      section: context.section,
      questions: questions ?? [],
      minutes: context.section.recommended_minutes,
      set: context.set,
      examType: context.examType,
      program: context.program,
    });
  } catch (error) {
    res.status(500).json({
      error: "Subtes belum bisa dimuat. Pastikan migrasi hierarki ujian sudah dijalankan.",
    });
  }
});
router.get("/api/practice/questions/:slug", requireIdentity, async (req, res) => {
  const parsed = sectionSchema.safeParse({ sectionSlug: req.params.slug });
  if (!parsed.success) return res.status(404).json({ error: "Kategori tidak ditemukan." });
  const { data: section } = await admin
    .from("practice_sections")
    .select("id,recommended_minutes")
    .eq("slug", parsed.data.sectionSlug)
    .is("exam_set_id", null)
    .maybeSingle();
  if (!section) return res.status(404).json({ error: "Kategori tidak ditemukan." });
  const { data: questions, error } = await loadSectionQuestions(section.id);
  if (error) return res.status(500).json({ error: "Soal belum bisa dimuat." });
  res.json({ questions, minutes: section.recommended_minutes });
});
router.post("/api/practice/start", requireIdentity, async (req, res) => {
  const parsed = startAttemptSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Subtes tidak valid." });
  let section;
  if ("sectionId" in parsed.data) {
    try {
      const context = await getActiveExamSection(parsed.data.sectionId);
      if (!context)
        return res.status(404).json({ error: "Subtes tidak ditemukan atau belum aktif." });
      section = context.section;
    } catch {
      return res.status(500).json({
        error: "Subtes belum bisa dimuat. Pastikan migrasi hierarki ujian sudah dijalankan.",
      });
    }
  } else {
    const { data, error } = await admin
      .from("practice_sections")
      .select("id")
      .eq("slug", parsed.data.sectionSlug)
      .is("exam_set_id", null)
      .single();
    if (error || !data) return res.status(404).json({ error: "Kategori lama tidak ditemukan." });
    section = data;
  }
  const { data: attempt, error } = await admin
    .from("practice_attempts")
    .insert({ participant_id: req.participant.id, section_id: section.id })
    .select("id")
    .single();
  if (error) return res.status(500).json({ error: "Percobaan tidak bisa dimulai." });
  res.json({ attemptId: attempt.id });
});

const answerSchema = z.object({
  attemptId: z.string().uuid(),
  questionId: z.guid(),
  selectedOption: z.enum(["A", "B", "C", "D", "E"]).nullable(),
  isFlagged: z.boolean(),
});

router.post("/api/practice/answer", requireIdentity, async (req, res) => {
  const parsed = answerSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Data jawaban tidak valid." });

  const { attemptId, questionId, selectedOption, isFlagged } = parsed.data;
  const { data: saved, error } = await admin.rpc("save_attempt_answer_for_participant", {
    participant: req.participant.id,
    target_attempt: attemptId,
    target_question: questionId,
    answer: selectedOption,
    flagged: isFlagged,
  });
  if (error) throw error;
  if (!saved)
    return res
      .status(409)
      .json({ error: "Percobaan sudah ditutup atau soal bukan bagian dari subtes ini." });
  res.json({ ok: true });
});

router.post("/api/practice/submit", requireIdentity, async (req, res) => {
  const parsed = attemptSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Percobaan tidak valid." });

  const { data: finished, error } = await admin.rpc("finish_attempt_for_participant", {
    participant: req.participant.id,
    target_attempt: parsed.data.attemptId,
  });
  if (error) throw error;
  if (!finished) return res.status(404).json({ error: "Percobaan tidak tersedia." });
  res.json({ ok: true });
});

router.get("/api/practice/review/:id", requireIdentity, async (req, res) => {
  if (!z.string().uuid().safeParse(req.params.id).success) {
    return res.status(400).json({ error: "ID percobaan tidak valid." });
  }

  const questions = [];
  const pageSize = 500;
  for (let offset = 0; ; offset += pageSize) {
    const { data, error } = await admin
      .rpc("review_attempt_for_participant", {
        participant: req.participant.id,
        target_attempt: req.params.id,
      })
      .range(offset, offset + pageSize - 1);
    if (error) throw error;
    questions.push(...data);
    if (data.length < pageSize) break;
  }
  if (!questions.length) {
    return res.status(404).json({ error: "Hasil latihan belum tersedia." });
  }
  res.json({ questions });
});
