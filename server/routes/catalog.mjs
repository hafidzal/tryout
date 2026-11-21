import { Router } from "express";
import { z } from "zod";
import { admin } from "../config/supabase.mjs";
import { requireIdentity } from "../middleware/identity.mjs";

export const router = Router();

router.get("/api/catalog/programs", requireIdentity, async (_req, res) => {
  const { data: programs, error } = await admin
    .from("exam_programs")
    .select("id,code,name,description,sort_order")
    .eq("is_active", true)
    .order("sort_order")
    .order("name");
  if (error)
    return res
      .status(500)
      .json({ error: "Katalog belum tersedia. Pastikan migrasi hierarki ujian sudah dijalankan." });
  res.json({ programs: programs ?? [] });
});

router.get("/api/catalog/programs/:code", requireIdentity, async (req, res) => {
  const { data: program, error: programError } = await admin
    .from("exam_programs")
    .select("id,code,name,description,sort_order")
    .eq("code", req.params.code)
    .eq("is_active", true)
    .maybeSingle();
  if (programError) return res.status(500).json({ error: "Program tes belum bisa dimuat." });
  if (!program)
    return res.status(404).json({ error: "Program tes tidak ditemukan atau belum aktif." });

  const { data: types, error: typeError } = await admin
    .from("exam_types")
    .select("id,program_id,code,name,description,sort_order")
    .eq("program_id", program.id)
    .eq("is_active", true)
    .order("sort_order")
    .order("name");
  if (typeError) return res.status(500).json({ error: "Jenis tes belum bisa dimuat." });

  const typeIds = (types ?? []).map((type) => type.id);
  let sets = [];
  if (typeIds.length) {
    const { data, error } = await admin
      .from("exam_sets")
      .select("id,exam_type_id,set_number,code,title,description,sort_order")
      .in("exam_type_id", typeIds)
      .eq("is_active", true)
      .order("sort_order")
      .order("set_number");
    if (error) return res.status(500).json({ error: "Daftar latihan belum bisa dimuat." });
    sets = data ?? [];
  }
  res.json({
    program,
    types: (types ?? []).map((type) => ({
      ...type,
      sets: sets.filter((set) => set.exam_type_id === type.id),
    })),
  });
});

router.get("/api/catalog/sets/:setId", requireIdentity, async (req, res) => {
  if (!z.string().uuid().safeParse(req.params.setId).success)
    return res.status(400).json({ error: "ID latihan tidak valid." });
  const { data: set, error: setError } = await admin
    .from("exam_sets")
    .select("id,exam_type_id,set_number,code,title,description,sort_order")
    .eq("id", req.params.setId)
    .eq("is_active", true)
    .maybeSingle();
  if (setError) return res.status(500).json({ error: "Latihan belum bisa dimuat." });
  if (!set) return res.status(404).json({ error: "Latihan tidak ditemukan atau belum aktif." });

  const { data: examType, error: typeError } = await admin
    .from("exam_types")
    .select("id,program_id,name,is_active")
    .eq("id", set.exam_type_id)
    .maybeSingle();
  if (typeError) return res.status(500).json({ error: "Jenis tes belum bisa dimuat." });
  if (!examType?.is_active) return res.status(404).json({ error: "Jenis tes tidak aktif." });
  const { data: program, error: programError } = await admin
    .from("exam_programs")
    .select("id,code,name,is_active")
    .eq("id", examType.program_id)
    .maybeSingle();
  if (programError) return res.status(500).json({ error: "Program tes belum bisa dimuat." });
  if (!program?.is_active) return res.status(404).json({ error: "Program tes tidak aktif." });
  const { data: sections, error: sectionError } = await admin
    .from("practice_sections")
    .select(
      "id,exam_set_id,slug,title,description,recommended_minutes,order_index,questions(count)",
    )
    .eq("exam_set_id", set.id)
    .order("order_index");
  if (sectionError) return res.status(500).json({ error: "Daftar subtes belum bisa dimuat." });
  res.json({
    program,
    examType,
    set,
    sections: sections.map(({ questions, ...section }) => ({
      ...section,
      question_count: questions[0]?.count ?? 0,
    })),
  });
});
