-- Hierarki bank latihan:
-- exam_programs (TES Kemala / TES Taruna)
--   -> exam_types (NST 1 / NST 2 / TPA)
--     -> exam_sets (latihan ke-1, ke-2, ...)
--       -> practice_sections (Verbal, Numerik, IPA, ...)
--         -> questions (sudah terhubung lewat section_id)
--
-- Migrasi ini hanya membuat struktur. Tidak menambahkan data katalog atau soal.

begin;

create table public.exam_programs (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code = lower(code) and code ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null,
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.exam_types (
  id uuid primary key default gen_random_uuid(),
  program_id uuid not null references public.exam_programs(id) on delete cascade,
  code text not null check (code = lower(code) and code ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null,
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint exam_types_program_code_key unique (program_id, code),
  constraint exam_types_program_name_key unique (program_id, name)
);

create table public.exam_sets (
  id uuid primary key default gen_random_uuid(),
  exam_type_id uuid not null references public.exam_types(id) on delete cascade,
  set_number integer not null check (set_number > 0),
  code text not null check (code = lower(code) and code ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  title text not null,
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint exam_sets_type_number_key unique (exam_type_id, set_number),
  constraint exam_sets_type_code_key unique (exam_type_id, code)
);

-- Existing practice_sections become the leaf sections for each exam set.
-- Existing rows stay valid with exam_set_id = NULL and continue to serve the
-- current Verbal/Kemampuan/Numerik flow until the app is migrated to the new catalog.
alter table public.practice_sections
  add column exam_set_id uuid references public.exam_sets(id) on delete cascade;

alter table public.practice_sections
  drop constraint if exists practice_sections_slug_key,
  drop constraint if exists practice_sections_slug_check,
  drop constraint if exists practice_sections_order_index_key;

create unique index practice_sections_legacy_slug_key
  on public.practice_sections (slug)
  where exam_set_id is null;

create unique index practice_sections_legacy_order_index_key
  on public.practice_sections (order_index)
  where exam_set_id is null;

create unique index practice_sections_exam_set_slug_key
  on public.practice_sections (exam_set_id, slug)
  where exam_set_id is not null;

create unique index practice_sections_exam_set_order_key
  on public.practice_sections (exam_set_id, order_index)
  where exam_set_id is not null;

create index exam_types_program_order_idx
  on public.exam_types (program_id, sort_order);

create index exam_sets_type_order_idx
  on public.exam_sets (exam_type_id, sort_order);

create index practice_sections_exam_set_idx
  on public.practice_sections (exam_set_id, order_index);

alter table public.exam_programs enable row level security;
alter table public.exam_types enable row level security;
alter table public.exam_sets enable row level security;

create policy "active exam programs visible to participants"
  on public.exam_programs for select to authenticated
  using (is_active and public.current_participant_id() is not null);

create policy "active exam types visible to participants"
  on public.exam_types for select to authenticated
  using (
    is_active
    and public.current_participant_id() is not null
    and exists (
      select 1 from public.exam_programs p
      where p.id = program_id and p.is_active
    )
  );

create policy "active exam sets visible to participants"
  on public.exam_sets for select to authenticated
  using (
    is_active
    and public.current_participant_id() is not null
    and exists (
      select 1
      from public.exam_types t
      join public.exam_programs p on p.id = t.program_id
      where t.id = exam_type_id and t.is_active and p.is_active
    )
  );

grant select on public.exam_programs, public.exam_types, public.exam_sets to authenticated;
grant all privileges on public.exam_programs, public.exam_types, public.exam_sets to service_role;
grant all privileges on public.practice_sections to service_role;

comment on table public.exam_programs is 'Katalog utama ujian, misalnya TES Kemala atau TES Taruna.';
comment on table public.exam_types is 'Jenis tes di dalam katalog utama, misalnya NST 1, NST 2, atau TPA.';
comment on table public.exam_sets is 'Edisi/latihan bernomor dari jenis tes, misalnya NST 1 Latihan 1.';
comment on column public.practice_sections.exam_set_id is 'Set induk; setiap baris adalah bagian tes seperti Verbal, Matematika, atau IPA.';

commit;
