-- Memindahkan soal yang masih berada di kategori lama ke subtes
-- TES Kemala -> NST 1 -> Latihan 1 yang memiliki slug sama.
-- Aman dijalankan ulang: soal yang sudah dipindahkan tidak akan diproses lagi.
-- Jalankan setelah migrasi hierarki dan seed katalog kemala_nst1_latihan1.sql.

begin;

with moved_questions as (
  update public.questions as question
  set section_id = target_section.id
  from public.practice_sections as legacy_section
  join public.practice_sections as target_section
    on target_section.slug = legacy_section.slug
  join public.exam_sets as exam_set
    on exam_set.id = target_section.exam_set_id
  join public.exam_types as exam_type
    on exam_type.id = exam_set.exam_type_id
  join public.exam_programs as exam_program
    on exam_program.id = exam_type.program_id
  where question.section_id = legacy_section.id
    and legacy_section.exam_set_id is null
    and legacy_section.slug in ('verbal', 'numerik', 'kemampuan')
    and exam_program.code = 'tes-kemala'
    and exam_type.code = 'nst-1'
    and exam_set.code = 'latihan-1'
  returning question.id as question_id, question.section_id as new_section_id, question.question_text
)
select
  moved_questions.question_id,
  moved_questions.question_text as soal,
  target_section.title as subtes,
  target_section.exam_set_id
from moved_questions
join public.practice_sections as target_section
  on target_section.id = moved_questions.new_section_id
order by target_section.order_index, moved_questions.question_id;

commit;
