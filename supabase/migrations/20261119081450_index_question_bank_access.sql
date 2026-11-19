set local lock_timeout = '5s';

-- Serve section reads in display order, including a tie-breaker for bulk imports.
create index if not exists questions_section_created_id_idx
  on public.questions (section_id, created_at, id);

-- Support foreign-key checks and cascades in both directions.
create index if not exists practice_attempts_section_idx
  on public.practice_attempts (section_id);

create index if not exists user_answers_question_idx
  on public.user_answers (question_id);

-- The composite indexes already cover these leftmost columns.
drop index if exists public.questions_section_idx;
drop index if exists public.answers_attempt_idx;
