-- RLS menentukan baris yang boleh diakses; GRANT menentukan tabel/fungsi yang boleh dipanggil.
-- Hak service_role hanya dipakai oleh server Next.js, tidak pernah oleh browser.
grant usage on schema public to anon, authenticated, service_role;

grant select on public.practice_sections, public.practice_attempts to authenticated;
grant select, insert, update on public.user_answers to authenticated;

grant all privileges on all tables in schema public to service_role;
grant all privileges on all sequences in schema public to service_role;
