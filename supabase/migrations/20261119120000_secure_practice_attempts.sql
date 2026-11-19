-- All participant writes and answer-key reads go through the Express API.
revoke all privileges on table public.questions, public.practice_attempts, public.user_answers
  from public, anon, authenticated;
drop policy if exists "answer owner inserts answers" on public.user_answers;
drop policy if exists "answer owner updates answers" on public.user_answers;
revoke execute on function public.start_practice_attempt(text),
  public.get_practice_questions(text), public.submit_practice_attempt(uuid),
  public.get_attempt_review(uuid) from public, anon, authenticated;
create function public.save_attempt_answer_for_participant(
  participant uuid, target_attempt uuid, target_question uuid, answer text, flagged boolean
)
returns boolean
language plpgsql
set search_path = ''
as $$
declare
  target_section uuid;
begin
  select a.section_id into target_section
  from public.practice_attempts a
  where a.id = target_attempt and a.participant_id = participant and a.status = 'in_progress'
  for update;

  if not found then
    return false;
  end if;

  if not exists (
    select 1 from public.questions q where q.id = target_question and q.section_id = target_section
  ) then
    return false;
  end if;

  insert into public.user_answers (attempt_id, question_id, selected_option, is_flagged)
  values (target_attempt, target_question, answer, flagged)
  on conflict (attempt_id, question_id) do update
  set selected_option = excluded.selected_option, is_flagged = excluded.is_flagged, updated_at = now();
  return true;
end;
$$;

create function public.finish_attempt_for_participant(participant uuid, target_attempt uuid)
returns boolean
language plpgsql
set search_path = ''
as $$
declare
  attempt public.practice_attempts%rowtype;
  total integer;
  correct integer;
begin
  select * into attempt from public.practice_attempts a
  where a.id = target_attempt and a.participant_id = participant
  for update;

  if not found then
    return false;
  end if;

  if attempt.status = 'completed' then
    return true;
  end if;

  select count(*), count(*) filter (where answers.selected_option = q.correct_option)
  into total, correct
  from public.questions q
  left join public.user_answers answers on answers.question_id = q.id
    and answers.attempt_id = target_attempt
  where q.section_id = attempt.section_id;

  update public.practice_attempts
  set status = 'completed', completed_at = now(), total_questions = total, total_correct = correct,
      score = case when total = 0 then 0 else round(correct * 100.0 / total)::integer end
  where id = target_attempt;
  return true;
end;
$$;

revoke execute on function public.save_attempt_answer_for_participant(uuid, uuid, uuid, text, boolean),
  public.finish_attempt_for_participant(uuid, uuid) from public, anon, authenticated;
grant execute on function public.save_attempt_answer_for_participant(uuid, uuid, uuid, text, boolean),
  public.finish_attempt_for_participant(uuid, uuid) to service_role;

create function public.review_attempt_for_participant(participant uuid, target_attempt uuid)
returns table (
  id uuid, question_text text, question_image_url text,
  option_a text, option_b text, option_c text, option_d text, option_e text,
  selected_option char(1), correct_option char(1), explanation text
)
language sql stable
set search_path = ''
as $$
  select q.id, q.question_text, q.question_image_url,
         q.option_a, q.option_b, q.option_c, q.option_d, q.option_e,
         answer.selected_option, q.correct_option, q.explanation
  from public.practice_attempts attempt
  join public.questions q on q.section_id = attempt.section_id
  left join public.user_answers answer on answer.question_id = q.id and answer.attempt_id = attempt.id
  where attempt.id = target_attempt and attempt.participant_id = participant and attempt.status = 'completed'
  order by q.created_at, q.id;
$$;

revoke execute on function public.review_attempt_for_participant(uuid, uuid) from public, anon, authenticated;
grant execute on function public.review_attempt_for_participant(uuid, uuid) to service_role;
