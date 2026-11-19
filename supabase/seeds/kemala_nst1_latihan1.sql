-- Data katalog awal: Tryout SMA Kemala Bhayangkara -> NST 1 -> Latihan 1
-- Tidak menambahkan soal. Jalankan setelah seluruh migrasi, termasuk
-- 20261119000000_exam_hierarchy.sql.

begin;

with upserted_program as (
  insert into public.exam_programs (code, name, description, sort_order, is_active)
  values (
    'tes-kemala',
    'Tryout SMA Kemala Bhayangkara',
    'Simulasi tes seleksi masuk SMA Kemala Bhayangkara.',
    1,
    true
  )
  on conflict (code) do update
    set name = excluded.name,
        description = excluded.description,
        sort_order = excluded.sort_order,
        is_active = true,
        updated_at = now()
  returning id, code, name
), upserted_exam_type as (
  insert into public.exam_types (program_id, code, name, description, sort_order, is_active)
  select id, 'nst-1', 'NST 1', 'Tes Verbal, Numerik, dan Kemampuan.', 1, true
  from upserted_program
  on conflict (program_id, code) do update
    set name = excluded.name,
        description = excluded.description,
        sort_order = excluded.sort_order,
        is_active = true,
        updated_at = now()
  returning id, program_id, code, name
), upserted_exam_set as (
  insert into public.exam_sets (exam_type_id, set_number, code, title, description, sort_order, is_active)
  select id, 1, 'latihan-1', 'NST 1 Latihan 1', 'Latihan pertama untuk NST 1.', 1, true
  from upserted_exam_type
  on conflict (exam_type_id, set_number) do update
    set code = excluded.code,
        title = excluded.title,
        description = excluded.description,
        sort_order = excluded.sort_order,
        is_active = true,
        updated_at = now()
  returning id, exam_type_id, set_number, code, title
), upserted_sections as (
  insert into public.practice_sections (exam_set_id, slug, title, description, order_index)
  select exam_set.id, section.slug, section.title, section.description, section.order_index
  from upserted_exam_set as exam_set
  cross join (values
    ('verbal', 'Tes Verbal', 'Subtes verbal untuk NST 1 Latihan 1.', 1),
    ('numerik', 'Tes Numerik', 'Subtes numerik untuk NST 1 Latihan 1.', 2),
    ('kemampuan', 'Tes Kemampuan', 'Subtes kemampuan untuk NST 1 Latihan 1.', 3)
  ) as section(slug, title, description, order_index)
  on conflict (exam_set_id, slug) where exam_set_id is not null do update
    set title = excluded.title,
        description = excluded.description,
        order_index = excluded.order_index
  returning id, exam_set_id, slug, title, order_index
)
select
  p.name as program,
  t.name as jenis_tes,
  s.title as latihan,
  sr.id as section_id,
  sr.title as subtes,
  sr.order_index
from upserted_program as p
join upserted_exam_type as t on t.program_id = p.id
join upserted_exam_set as s on s.exam_type_id = t.id
join upserted_sections as sr on sr.exam_set_id = s.id
order by sr.order_index;

commit;
