-- Run once in Supabase SQL Editor after deploying application assets.
-- This is a SQL Editor bundle, not a Supabase CLI migration.

begin;

-- 20261120130000_seed_kemala_nst2_latihan1.sql
-- Cambridge IGCSE ESL 0510/11, May/June 2024. Adapted for automatic scoring.
do $$
begin
  if not exists (select 1 from public.exam_programs where code = 'tes-kemala') then
    raise exception 'Katalog tes-kemala harus tersedia sebelum mengimpor NST 2.';
  end if;
end;
$$;

insert into public.exam_types (program_id, code, name, description, sort_order)
select id, 'nst-2', 'NST 2', 'English, Math, Biology, Chemistry, dan Physics.', 2
from public.exam_programs
where code = 'tes-kemala'
on conflict (program_id, code) do nothing;

insert into public.exam_sets (exam_type_id, set_number, code, title, description, sort_order)
select t.id, 1, 'latihan-1', 'NST 2 Latihan 1', 'Latihan pertama untuk NST 2.', 1
from public.exam_types t
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-kemala' and t.code = 'nst-2'
on conflict (exam_type_id, set_number) do nothing;

create temporary table nst2_target on commit drop as
select e.id
from public.exam_sets e
join public.exam_types t on t.id = e.exam_type_id
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-kemala' and t.code = 'nst-2' and e.set_number = 1;

insert into public.practice_sections (
  exam_set_id, slug, title, description, order_index, recommended_minutes
)
select target.id, section.slug, section.title, section.description, section.position, section.minutes
from nst2_target target
cross join (values
  ('english', 'English Test', 'Reading comprehension dan analisis tugas menulis.', 1, 45),
  ('math', 'Math Test', 'Latihan matematika.', 2, 30),
  ('biology', 'Biology Test', 'Latihan biologi.', 3, 30),
  ('chemistry', 'Chemistry Test', 'Latihan kimia.', 4, 30),
  ('physics', 'Physics Test', 'Latihan fisika.', 5, 30)
) as section(slug, title, description, position, minutes)
on conflict (exam_set_id, slug) where exam_set_id is not null do nothing;

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, created_at
)
select q.id, s.id, q.prompt, q.a, q.b, q.c, q.d, q.e, q.answer, q.explanation,
       now() + q.position * interval '1 microsecond'
from (values
    ('a7200000-0000-4000-8000-000000000001'::uuid, 1, 'Cosplay

Lana Bridges enjoys dressing up as characters from films, books and games. Fans were already wearing costumes at a science-fiction convention in 1939, but a Japanese man coined the term “cosplay” in 1984. Participation grew rapidly from around 1990.

Lana enjoys science fiction, but fantasy is her favourite genre. She has met many friends, become more confident and grown more creative by designing costumes. She has also learnt to sew. Of the competitions she mentions, the World Cosplay Summit in Japan is the best known. After portraying characters including an old man, she is now preparing a non-human role. She prefers to keep her costumes for reuse and hopes to earn a living taking and selling photographs at cosplay events.

When was the term ‘cosplay’ invented?', '1939', '1984', '1990', '2003', '', 'B', 'The activity dates back to 1939, but the term was coined in 1984.'),
    ('a7200000-0000-4000-8000-000000000002'::uuid, 2, 'Cosplay

Lana Bridges enjoys dressing up as characters from films, books and games. Fans were already wearing costumes at a science-fiction convention in 1939, but a Japanese man coined the term “cosplay” in 1984. Participation grew rapidly from around 1990.

Lana enjoys science fiction, but fantasy is her favourite genre. She has met many friends, become more confident and grown more creative by designing costumes. She has also learnt to sew. Of the competitions she mentions, the World Cosplay Summit in Japan is the best known. After portraying characters including an old man, she is now preparing a non-human role. She prefers to keep her costumes for reuse and hopes to earn a living taking and selling photographs at cosplay events.

What type of cosplay does Lana prefer?', 'Historical', 'Science fiction', 'Fantasy', 'Sports', '', 'C', 'Fantasy is Lana’s favourite genre.'),
    ('a7200000-0000-4000-8000-000000000003'::uuid, 3, 'Cosplay

Lana Bridges enjoys dressing up as characters from films, books and games. Fans were already wearing costumes at a science-fiction convention in 1939, but a Japanese man coined the term “cosplay” in 1984. Participation grew rapidly from around 1990.

Lana enjoys science fiction, but fantasy is her favourite genre. She has met many friends, become more confident and grown more creative by designing costumes. She has also learnt to sew. Of the competitions she mentions, the World Cosplay Summit in Japan is the best known. After portraying characters including an old man, she is now preparing a non-human role. She prefers to keep her costumes for reuse and hopes to earn a living taking and selling photographs at cosplay events.

What is the most famous cosplay contest called?', 'World Cosplay Summit', 'EuroCosplay', 'Nordic Cosplay Championship', 'World Science-Fiction Convention', '', 'A', 'The World Cosplay Summit in Japan is described as the best known.'),
    ('a7200000-0000-4000-8000-000000000004'::uuid, 4, 'Cosplay

Lana Bridges enjoys dressing up as characters from films, books and games. Fans were already wearing costumes at a science-fiction convention in 1939, but a Japanese man coined the term “cosplay” in 1984. Participation grew rapidly from around 1990.

Lana enjoys science fiction, but fantasy is her favourite genre. She has met many friends, become more confident and grown more creative by designing costumes. She has also learnt to sew. Of the competitions she mentions, the World Cosplay Summit in Japan is the best known. After portraying characters including an old man, she is now preparing a non-human role. She prefers to keep her costumes for reuse and hopes to earn a living taking and selling photographs at cosplay events.

What type of character is Lana planning to portray next?', 'An eighteenth-century soldier', 'An old man', 'A famous photographer', 'A non-human character', '', 'D', 'She is preparing a costume for a non-human role.'),
    ('a7200000-0000-4000-8000-000000000005'::uuid, 5, 'Cosplay

Lana Bridges enjoys dressing up as characters from films, books and games. Fans were already wearing costumes at a science-fiction convention in 1939, but a Japanese man coined the term “cosplay” in 1984. Participation grew rapidly from around 1990.

Lana enjoys science fiction, but fantasy is her favourite genre. She has met many friends, become more confident and grown more creative by designing costumes. She has also learnt to sew. Of the competitions she mentions, the World Cosplay Summit in Japan is the best known. After portraying characters including an old man, she is now preparing a non-human role. She prefers to keep her costumes for reuse and hopes to earn a living taking and selling photographs at cosplay events.

How would Lana like to make money from cosplay?', 'By selling her costumes', 'By selling photographs taken at events', 'By promoting products', 'By organising conventions', '', 'B', 'She wants to attend cosplay events and charge for the photographs she takes.'),
    ('a7200000-0000-4000-8000-000000000006'::uuid, 6, 'Cosplay

Lana Bridges enjoys dressing up as characters from films, books and games. Fans were already wearing costumes at a science-fiction convention in 1939, but a Japanese man coined the term “cosplay” in 1984. Participation grew rapidly from around 1990.

Lana enjoys science fiction, but fantasy is her favourite genre. She has met many friends, become more confident and grown more creative by designing costumes. She has also learnt to sew. Of the competitions she mentions, the World Cosplay Summit in Japan is the best known. After portraying characters including an old man, she is now preparing a non-human role. She prefers to keep her costumes for reuse and hopes to earn a living taking and selling photographs at cosplay events.

Which three benefits does Lana associate with taking up cosplay?', 'More friends, more money and more free time', 'Better photography, more travel and better health', 'More friends, greater confidence and greater creativity', 'More confidence, prize money and more free time', '', 'C', 'She mentions making friends, gaining confidence and becoming more creative.'),
    ('a7200000-0000-4000-8000-000000000007'::uuid, 7, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who suggests why wild swimming is better than swimming in a pool?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'C', 'Omar prefers fresh air to pool chemicals.'),
    ('a7200000-0000-4000-8000-000000000008'::uuid, 8, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who explains why they avoid saying where they swim?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'B', 'Emine says that regular swimmers value the privacy of their favourite spots.'),
    ('a7200000-0000-4000-8000-000000000009'::uuid, 9, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who says they prefer to go wild swimming alone?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'A', 'Conor enjoys the occasions when he swims by himself most.'),
    ('a7200000-0000-4000-8000-000000000010'::uuid, 10, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who was surprised to see wildlife while swimming?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'D', 'A seal appeared next to Ana unexpectedly.'),
    ('a7200000-0000-4000-8000-000000000011'::uuid, 11, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who describes the effect of wild swimming on their state of mind?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'A', 'Conor says he always feels more positive afterwards.'),
    ('a7200000-0000-4000-8000-000000000012'::uuid, 12, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who says they will go wild swimming whatever the weather?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'D', 'Ana says cold or wet weather does not stop her.'),
    ('a7200000-0000-4000-8000-000000000013'::uuid, 13, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who suggests that a memory of wild swimming might have been inaccurate?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'C', 'Omar remembered enjoying the sea but needed his friend to remind him that he had worried about creatures below.'),
    ('a7200000-0000-4000-8000-000000000014'::uuid, 14, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who offers advice to people who are new to wild swimming?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'B', 'Emine recommends entering gradually and warming up quickly afterwards.'),
    ('a7200000-0000-4000-8000-000000000015'::uuid, 15, 'Wild swimming

A. Conor swims in his local river when the weather is warm enough. He always comes out feeling more positive. Friends sometimes join him, but he most enjoys swimming by himself. Old family photos show bright sun over the Scottish sea, although he remembers the water being icy.

B. Emine keeps her coastal swimming spots private because regular swimmers value their privacy. She avoids the sea when it is too windy. Her advice for beginners is to enter gradually, let their bodies adjust and warm up soon afterwards.

C. Omar remembers enjoying the cool sea on his first swim. A friend recently reminded him that he had also worried about creatures beneath him, a detail he had forgotten. Given the choice between fresh air and pool chemicals, Omar chooses fresh air.

D. Ana shares swimming locations through her club’s blog. Cold or wet weather does not stop her. She knows that entering the water alone is unwise, but has done so when no one else turned up. A seal once surfaced beside her unexpectedly.

Who suggests that they have done something risky while wild swimming?', 'Conor', 'Emine', 'Omar', 'Ana', '', 'D', 'Ana has entered the water alone even though she knows this is unwise.'),
    ('a7200000-0000-4000-8000-000000000016'::uuid, 16, 'Car-free cities

Robert Curry investigates ways cities can reduce car journeys. Melbourne removed some parking spaces. Barcelona created zones where most drivers cannot enter. London began charging drivers to enter its centre, and a Rotterdam medical centre charged staff to park outside work. Better public transport can also give residents alternatives.

Robert tried renting an e-bike, sharing a car with friends and making a personal travel plan based on individual advice. When he lived in Bologna, he also tried an app that logged environmentally friendly trips. Most early users said they drove less, but the study did not measure trips or distances by car.

Which set lists four restrictions or charges introduced to reduce car use?', 'Wider roads, free parking, more petrol stations and lower road charges', 'Fewer parking spaces, car-free zones, city-centre entry charges and workplace parking charges', 'Shared cars, rented e-bikes, travel plans and walking apps', 'Electric buses, cycle lanes, lower fuel taxes and free workplace parking', '', 'B', 'The examples are parking removal in Melbourne, restricted zones in Barcelona, entry charges in London and parking charges at the Rotterdam workplace.'),
    ('a7200000-0000-4000-8000-000000000017'::uuid, 17, 'Car-free cities

Robert Curry investigates ways cities can reduce car journeys. Melbourne removed some parking spaces. Barcelona created zones where most drivers cannot enter. London began charging drivers to enter its centre, and a Rotterdam medical centre charged staff to park outside work. Better public transport can also give residents alternatives.

Robert tried renting an e-bike, sharing a car with friends and making a personal travel plan based on individual advice. When he lived in Bologna, he also tried an app that logged environmentally friendly trips. Most early users said they drove less, but the study did not measure trips or distances by car.

Which three alternatives did Robert try for himself?', 'Moving house, buying a car and cycling to another city', 'Paying workplace parking charges, buying a bus and building a bike lane', 'Renting an e-bike, sharing a car and making a personal travel plan', 'Making parking free, creating car-free zones and introducing congestion charges', '', 'C', 'Robert rented an e-bike, shared a car and made a personal travel plan. He also tried an app while living in Bologna.'),
    ('a7200000-0000-4000-8000-000000000018'::uuid, 18, 'ToddlerLab

A reporter visits ToddlerLab at the University of London and meets Serena, a six-year-old taking part in a study of brain development. She looks like an ordinary child except for the wired cap she is wearing.

Researchers have studied babies’ eye movements and brain signals for years. Studying young children has been harder because the old equipment required them to stay still, which is difficult at that age. New wearable technology allows them to move during tasks.

Serena wears gloves covered in reflective material so that ceiling cameras can track her hand movements. For a building task, she first watches a video of an adult releasing blocks and using them to construct a house. Serena copies the steps. The researchers want to understand how children learn to follow complex instructions, which she found harder at age three.

Before leaving, the reporter asks Serena what she thinks of the lab. Serena says she likes the games while running around the room. As she does so, she whispers that she would like to be a scientist.

In the first paragraph, what makes Serena stand out?', 'She is unusually clever.', 'She is wearing a special device.', 'She is the only participant in an experiment.', '', '', 'B', 'She is wearing a cap with wires sticking out.'),
    ('a7200000-0000-4000-8000-000000000019'::uuid, 19, 'ToddlerLab

A reporter visits ToddlerLab at the University of London and meets Serena, a six-year-old taking part in a study of brain development. She looks like an ordinary child except for the wired cap she is wearing.

Researchers have studied babies’ eye movements and brain signals for years. Studying young children has been harder because the old equipment required them to stay still, which is difficult at that age. New wearable technology allows them to move during tasks.

Serena wears gloves covered in reflective material so that ceiling cameras can track her hand movements. For a building task, she first watches a video of an adult releasing blocks and using them to construct a house. Serena copies the steps. The researchers want to understand how children learn to follow complex instructions, which she found harder at age three.

Before leaving, the reporter asks Serena what she thinks of the lab. Serena says she likes the games while running around the room. As she does so, she whispers that she would like to be a scientist.

What information does the second paragraph give?', 'What has been learned from studying babies’ brains.', 'How babies’ brains differ from those of young children.', 'Why young children’s brains have been harder to study.', '', '', 'C', 'The old equipment required children to sit still, which was difficult for them.'),
    ('a7200000-0000-4000-8000-000000000020'::uuid, 20, 'ToddlerLab

A reporter visits ToddlerLab at the University of London and meets Serena, a six-year-old taking part in a study of brain development. She looks like an ordinary child except for the wired cap she is wearing.

Researchers have studied babies’ eye movements and brain signals for years. Studying young children has been harder because the old equipment required them to stay still, which is difficult at that age. New wearable technology allows them to move during tasks.

Serena wears gloves covered in reflective material so that ceiling cameras can track her hand movements. For a building task, she first watches a video of an adult releasing blocks and using them to construct a house. Serena copies the steps. The researchers want to understand how children learn to follow complex instructions, which she found harder at age three.

Before leaving, the reporter asks Serena what she thinks of the lab. Serena says she likes the games while running around the room. As she does so, she whispers that she would like to be a scientist.

Why is Serena asked to wear gloves?', 'To make her fingers more visible.', 'To protect some equipment.', 'To record her movements.', '', '', 'C', 'Ceiling cameras use the reflective material on the gloves to track her hand movements.'),
    ('a7200000-0000-4000-8000-000000000021'::uuid, 21, 'ToddlerLab

A reporter visits ToddlerLab at the University of London and meets Serena, a six-year-old taking part in a study of brain development. She looks like an ordinary child except for the wired cap she is wearing.

Researchers have studied babies’ eye movements and brain signals for years. Studying young children has been harder because the old equipment required them to stay still, which is difficult at that age. New wearable technology allows them to move during tasks.

Serena wears gloves covered in reflective material so that ceiling cameras can track her hand movements. For a building task, she first watches a video of an adult releasing blocks and using them to construct a house. Serena copies the steps. The researchers want to understand how children learn to follow complex instructions, which she found harder at age three.

Before leaving, the reporter asks Serena what she thinks of the lab. Serena says she likes the games while running around the room. As she does so, she whispers that she would like to be a scientist.

How does Serena begin her house-building task?', 'By describing her design.', 'By watching a short video.', 'By choosing what material to use.', '', '', 'B', 'She first watches a recording of an adult demonstrating what to do.'),
    ('a7200000-0000-4000-8000-000000000022'::uuid, 22, 'ToddlerLab

A reporter visits ToddlerLab at the University of London and meets Serena, a six-year-old taking part in a study of brain development. She looks like an ordinary child except for the wired cap she is wearing.

Researchers have studied babies’ eye movements and brain signals for years. Studying young children has been harder because the old equipment required them to stay still, which is difficult at that age. New wearable technology allows them to move during tasks.

Serena wears gloves covered in reflective material so that ceiling cameras can track her hand movements. For a building task, she first watches a video of an adult releasing blocks and using them to construct a house. Serena copies the steps. The researchers want to understand how children learn to follow complex instructions, which she found harder at age three.

Before leaving, the reporter asks Serena what she thinks of the lab. Serena says she likes the games while running around the room. As she does so, she whispers that she would like to be a scientist.

What is the house-building task meant to show about young children?', 'How they follow instructions.', 'How they develop creativity.', 'How they remember details.', '', '', 'A', 'The researchers are studying how children understand and follow a set of complex instructions.'),
    ('a7200000-0000-4000-8000-000000000023'::uuid, 23, 'ToddlerLab

A reporter visits ToddlerLab at the University of London and meets Serena, a six-year-old taking part in a study of brain development. She looks like an ordinary child except for the wired cap she is wearing.

Researchers have studied babies’ eye movements and brain signals for years. Studying young children has been harder because the old equipment required them to stay still, which is difficult at that age. New wearable technology allows them to move during tasks.

Serena wears gloves covered in reflective material so that ceiling cameras can track her hand movements. For a building task, she first watches a video of an adult releasing blocks and using them to construct a house. Serena copies the steps. The researchers want to understand how children learn to follow complex instructions, which she found harder at age three.

Before leaving, the reporter asks Serena what she thinks of the lab. Serena says she likes the games while running around the room. As she does so, she whispers that she would like to be a scientist.

What does ‘as she does so’ refer to in the final paragraph?', 'Speaking quietly.', 'Moving rapidly.', 'Visiting the lab.', '', '', 'B', 'It refers to Serena running around the room.'),
    ('a7200000-0000-4000-8000-000000000024'::uuid, 24, 'Writing task analysis

Choose the plan that best addresses the writing task.

You will help at a sports event next month. Which plan best fits an email to a friend about it?', 'List the event rules and ask the organisers for a paid role.', 'Describe the event, explain why you volunteered and say what you will do to help.', 'Write a formal complaint about the event venue.', 'Review last year’s results and predict the winners.', '', 'B', 'The email should explain the event, your reason for helping and what your role will involve.'),
    ('a7200000-0000-4000-8000-000000000025'::uuid, 25, 'Writing task analysis

Choose the plan that best addresses the writing task.

You are writing a review of a new teen magazine for your school website. Which plan best fits the task?', 'Copy the magazine’s contents page without commenting.', 'Write a private message asking a friend to buy the magazine.', 'Summarise the history of magazines without discussing this one.', 'Describe the magazine, assess its strengths and weaknesses and give a recommendation with reasons.', '', 'D', 'A useful review evaluates the magazine and gives the intended readers a reasoned recommendation.')
) as q(id, position, prompt, a, b, c, d, e, answer, explanation)
cross join nst2_target target
join public.practice_sections s on s.exam_set_id = target.id and s.slug = 'english'
on conflict (id) do nothing;

-- 20261120140000_seed_kemala_nst2_latihan1_math.sql
-- Cambridge IGCSE Mathematics 0580/11 (Core), May/June 2024.
-- Adapted for automatic scoring. Apply after the NST 2 catalog migration.
create temporary table nst2_math_target on commit drop as
select s.id
from public.practice_sections s
join public.exam_sets e on e.id = s.exam_set_id
join public.exam_types t on t.id = e.exam_type_id
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-kemala' and t.code = 'nst-2' and e.set_number = 1 and s.slug = 'math';

do $$
begin
  if (select count(*) from nst2_math_target) <> 1 then
    raise exception 'Subtes Math NST 2 Latihan 1 belum tersedia. Jalankan migrasi katalog NST 2.';
  end if;
end;
$$;

update public.practice_sections
set recommended_minutes = 60
where id = (select id from nst2_math_target);

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, question_image_url, created_at
)
select q.id, target.id, q.prompt, q.a, q.b, q.c, q.d, '', q.answer, q.explanation,
       q.image_url, now() + q.position * interval '1 microsecond'
from (values
    ('a7210000-0000-4000-8000-000000000001'::uuid, 1, 'Write 0.8 as a fraction in its simplest form.', '1/8', '4/5', '8/100', '5/4', 'B', '0.8 = 8/10 = 4/5.', null),
    ('a7210000-0000-4000-8000-000000000002'::uuid, 2, 'Write 28% as a decimal.', '2.8', '0.028', '0.28', '28', 'C', '28 ÷ 100 = 0.28.', null),
    ('a7210000-0000-4000-8000-000000000003'::uuid, 3, 'Round 4876 to the nearest hundred.', '4900', '4800', '4880', '5000', 'A', 'The tens digit is 7, so round up to 4900.', null),
    ('a7210000-0000-4000-8000-000000000004'::uuid, 4, 'On a scale drawing, the horizontal and vertical differences between A and B are 105 mm and 23 mm. What is the length of AB to the nearest millimetre?', '105 mm', '112 mm', '128 mm', '107 mm', 'D', 'By Pythagoras, √(105² + 23²) ≈ 107.49 mm, which rounds to 107 mm.', null),
    ('a7210000-0000-4000-8000-000000000005'::uuid, 5, 'Use the graph to find the distance the bus travels in the first 50 minutes.', '8 km', '10 km', '12 km', '6 km', 'B', 'Fifty minutes after 14:00 is 14:50. The distance at that point is 10 km.', '/questions/nst2-math-1/bus-journey.webp'),
    ('a7210000-0000-4000-8000-000000000006'::uuid, 6, 'Use the graph to find how long the bus is stationary.', '20 min', '30 min', '40 min', '60 min', 'C', 'The graph is horizontal from 15:00 to 15:40, so the bus is stationary for 40 minutes.', '/questions/nst2-math-1/bus-journey.webp'),
    ('a7210000-0000-4000-8000-000000000007'::uuid, 7, 'What is the order of rotational symmetry of a non-square rhombus?', '2', '1', '3', '4', 'A', 'A non-square rhombus coincides with itself after rotations of 180° and 360°.', null),
    ('a7210000-0000-4000-8000-000000000008'::uuid, 8, 'Each square on the grid has an area of 1 cm². Find the area of the outlined shape.', '10 cm²', '11 cm²', '14 cm²', '12 cm²', 'D', 'The rectangle has area 5 × 2 = 10 cm². The triangle below has area ½ × 4 × 1 = 2 cm².', '/questions/nst2-math-1/area-grid.webp'),
    ('a7210000-0000-4000-8000-000000000009'::uuid, 9, 'Work out 28 − 16 ÷ 2.', '6', '12', '20', '22', 'C', 'Do the division first: 16 ÷ 2 = 8, so 28 − 8 = 20.', null),
    ('a7210000-0000-4000-8000-000000000010'::uuid, 10, 'Find the reciprocal of 4/5.', '4/5', '5/4', '−4/5', '1/5', 'B', 'The reciprocal is 1 ÷ (4/5) = 5/4.', null),
    ('a7210000-0000-4000-8000-000000000011'::uuid, 11, 'On Monday the temperature was −27 °C. On Tuesday it was 15 °C higher. What was Tuesday’s temperature?', '−12 °C', '−42 °C', '12 °C', '42 °C', 'A', '−27 + 15 = −12.', null),
    ('a7210000-0000-4000-8000-000000000012'::uuid, 12, 'Which lines through the centre are lines of symmetry of the shape?', 'The horizontal line only', 'The two diagonal lines only', 'The horizontal and vertical lines only', 'The horizontal, vertical and both diagonal lines', 'C', 'Reflection across either the horizontal or vertical centre line preserves the shape. Diagonal reflection swaps arms of different lengths.', '/questions/nst2-math-1/symmetry.webp'),
    ('a7210000-0000-4000-8000-000000000013'::uuid, 13, 'The graph shows sides AB and BC of parallelogram ABCD. Find the coordinates of D.', '(−3, 3)', '(−11, 3)', '(3, 7)', '(−3, 7)', 'D', 'The displacement from B to C is (4, 2). Add it to A = (−7, 5) to obtain D = (−3, 7).', '/questions/nst2-math-1/parallelogram.webp'),
    ('a7210000-0000-4000-8000-000000000014'::uuid, 14, 'A cuboid has dimensions 15 cm, 6 cm and h cm. Its total surface area is 369 cm². Find h.', '4.5 cm', '3 cm', '6 cm', '9 cm', 'A', '369 = 2(15 × 6 + 15h + 6h) = 180 + 42h. Therefore h = 189 ÷ 42 = 4.5.', null),
    ('a7210000-0000-4000-8000-000000000015'::uuid, 15, 'The probability that Geetha picks a wooden toy is 0.6. Find the probability that she does not pick a wooden toy.', '0.6', '0.06', '0.4', '1.6', 'C', 'The complementary probability is 1 − 0.6 = 0.4.', null),
    ('a7210000-0000-4000-8000-000000000016'::uuid, 16, 'A box contains wooden, plastic and metal toys. There are 14 plastic and 14 metal toys. P(wooden) = 0.6. Which row gives the number of wooden toys, P(plastic) and P(metal), respectively?', '28, 0.2, 0.2', '42, 0.2, 0.2', '42, 0.4, 0.4', '70, 0.2, 0.2', 'B', 'The 28 non-wooden toys are 40% of the total, so there are 70 toys, 42 of them wooden. Each other type has probability 14/70 = 0.2.', null),
    ('a7210000-0000-4000-8000-000000000017'::uuid, 17, 'Sequence A has nth term 60 − 4n and sequence B has nth term n² − 300. What are their fifth terms, respectively?', '56 and −299', '40 and −295', '44 and −284', '40 and −275', 'D', 'Substitute n = 5: 60 − 4(5) = 40 and 5² − 300 = −275.', null),
    ('a7210000-0000-4000-8000-000000000018'::uuid, 18, 'Where does the line y = 3x − 5 cross the y-axis?', '(0, −5)', '(−5, 0)', '(0, 3)', '(5/3, 0)', 'A', 'On the y-axis x = 0, which gives y = −5.', null),
    ('a7210000-0000-4000-8000-000000000019'::uuid, 19, 'Estimate (28.2 − 5.6) ÷ (4.2 × 1.68) by rounding each number to one significant figure.', '2.5', '6', '3', '12', 'C', 'The estimate is (30 − 6) ÷ (4 × 2) = 24 ÷ 8 = 3.', null),
    ('a7210000-0000-4000-8000-000000000020'::uuid, 20, 'Factorise 36x² + 40x completely.', '4x(9x + 40)', '4x(9x + 10)', '4(9x + 10)', 'x(36x + 40)', 'B', 'The greatest common factor is 4x. Dividing the terms by 4x gives 9x and 10.', null),
    ('a7210000-0000-4000-8000-000000000021'::uuid, 21, 'A rectangle has length 3x − 12 and width x + 7. Find its perimeter in simplest form.', '4x − 5', '8x + 10', '6x − 24', '8x − 10', 'D', 'The perimeter is 2[(3x − 12) + (x + 7)] = 2(4x − 5).', null),
    ('a7210000-0000-4000-8000-000000000022'::uuid, 22, 'O is the centre of a circle and P lies on the circle. What is the name of segment OP?', 'Radius', 'Diameter', 'Chord', 'Tangent', 'A', 'A segment from the centre to a point on the circle is a radius.', null),
    ('a7210000-0000-4000-8000-000000000023'::uuid, 23, 'O is the centre of a circle and P lies on the circle. Which line is tangent to the circle at P?', 'The line through O perpendicular to OP', 'The line through O and P', 'The line through P perpendicular to OP', 'Any line through P', 'C', 'The tangent at P is perpendicular to the radius OP at the point of contact.', null),
    ('a7210000-0000-4000-8000-000000000024'::uuid, 24, 'Find the greatest odd number that is a factor of both 140 and 210.', '7', '21', '70', '35', 'D', 'The greatest common factor is 70 = 2 × 35, so its greatest odd factor is 35.', null),
    ('a7210000-0000-4000-8000-000000000025'::uuid, 25, 'Calculate ∛343 − √40.96.', '−0.6', '0.6', '3.4', '13.4', 'B', '∛343 = 7 and √40.96 = 6.4. Their difference is 0.6.', null),
    ('a7210000-0000-4000-8000-000000000026'::uuid, 26, 'Calculate (192 + 4 × 16) raised to the power 1.25.', '1024', '256', '320', '512', 'A', '192 + 4 × 16 = 256. Since 1.25 = 5/4, the result is the fourth root of 256 raised to the fifth power, 4⁵ = 1024.', null),
    ('a7210000-0000-4000-8000-000000000027'::uuid, 27, 'Find 137 raised to the power zero.', '0', '137', '1', '−1', 'C', 'Any nonzero number raised to the power zero is 1.', null),
    ('a7210000-0000-4000-8000-000000000028'::uuid, 28, 'If 7¹² ÷ 7ᵖ = 7¹⁷, find p.', '5', '−5', '17', '29', 'B', 'Dividing powers with the same base gives 12 − p = 17, hence p = −5.', null),
    ('a7210000-0000-4000-8000-000000000029'::uuid, 29, 'Calculate (1.827 × 10⁶) ÷ 9000. Give your answer in standard form.', '2.03 × 10³', '2.03 × 10⁻²', '1.827 × 10²', '2.03 × 10²', 'D', '1,827,000 ÷ 9000 = 203 = 2.03 × 10².', null),
    ('a7210000-0000-4000-8000-000000000030'::uuid, 30, 'Solve the simultaneous equations 6x + 2y = 29 and 3x − 4y = 17.', 'x = 5, y = −0.5', 'x = 5, y = 0.5', 'x = 4, y = 2.5', 'x = −0.5, y = 5', 'A', 'Double the second equation and subtract it from the first to obtain 10y = −5. Then 6x − 1 = 29, so x = 5.', null),
    ('a7210000-0000-4000-8000-000000000031'::uuid, 31, 'Convert 9.6 km/h to m/s. Give your answer to three significant figures.', '0.267 m/s', '3.46 m/s', '2.67 m/s', '34.6 m/s', 'C', 'Multiply by 1000 and divide by 3600: 9.6 ÷ 3.6 = 2.666…, which rounds to 2.67.', null),
    ('a7210000-0000-4000-8000-000000000032'::uuid, 32, 'Find the nth term of the sequence 11, 18, 25, 32, 39, …', '7n + 11', '7n + 4', '4n + 7', '11n − 4', 'B', 'The common difference is 7. At n = 1 the term is 11, so the constant is 11 − 7 = 4.', null),
    ('a7210000-0000-4000-8000-000000000033'::uuid, 33, 'A right isosceles triangle has perpendicular sides JK and JL, both 12.8 cm long. A semicircle with diameter JL is attached along JL outside the triangle. Find the total area to three significant figures.', '146 cm²', '82.0 cm²', '128 cm²', '211 cm²', 'A', 'The triangle has area ½ × 12.8² = 81.92 cm². The semicircle has area ½π × 6.4² ≈ 64.34 cm². Total ≈ 146.26 cm².', null),
    ('a7210000-0000-4000-8000-000000000034'::uuid, 34, 'A right isosceles triangle has perpendicular sides JK and JL, both 12.8 cm long. A semicircle with diameter JL is attached along JL outside the triangle. Find the outer perimeter to three significant figures.', '38.2 cm', '43.7 cm', '51.0 cm', '63.8 cm', 'C', 'Add JK = 12.8, KL = 12.8√2 and the semicircle arc 6.4π. The shared diameter is inside the shape. The sum is approximately 51.01 cm.', null)
) as q(id, position, prompt, a, b, c, d, answer, explanation, image_url)
cross join nst2_math_target target
on conflict (id) do nothing;

-- 20261120150000_seed_kemala_nst2_latihan1_biology.sql
-- Cambridge IGCSE Biology 0610/11 (Core), May/June 2024.
-- Adapted for automatic scoring. Apply after the NST 2 catalog migration.
create temporary table nst2_biology_target on commit drop as
select s.id
from public.practice_sections s
join public.exam_sets e on e.id = s.exam_set_id
join public.exam_types t on t.id = e.exam_type_id
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-kemala' and t.code = 'nst-2' and e.set_number = 1 and s.slug = 'biology';

do $$
begin
  if (select count(*) from nst2_biology_target) <> 1 then
    raise exception 'Subtes Biology NST 2 Latihan 1 belum tersedia. Jalankan migrasi katalog NST 2.';
  end if;
end;
$$;

update public.practice_sections
set recommended_minutes = 45
where id = (select id from nst2_biology_target);

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, question_image_url, created_at
)
select q.id, target.id, q.prompt, q.a, q.b, q.c, q.d, '', q.answer, q.explanation,
       q.image_url, now() + q.position * interval '1 microsecond'
from (values
    ('a7220000-0000-4000-8000-000000000001'::uuid, 1, 'Which process removes excess carbon dioxide from the body?', 'Excretion', 'Movement', 'Nutrition', 'Respiration', 'A', 'Excess carbon dioxide is a metabolic waste.', null),
    ('a7220000-0000-4000-8000-000000000002'::uuid, 2, 'Which group does the elephant hawk-moth belong to?', 'Arachnids', 'Crustaceans', 'Insects', 'Myriapods', 'C', 'A moth has the features of an insect, including wings and six legs.', '/questions/nst2-biology-1/q02.webp'),
    ('a7220000-0000-4000-8000-000000000003'::uuid, 3, 'What is a species?', 'Animals that reproduce asexually', 'Organisms that can reproduce to produce fertile offspring', 'Plants living together', 'Vertebrates that reproduce sexually', 'B', 'Members can interbreed and produce fertile offspring.', null),
    ('a7220000-0000-4000-8000-000000000004'::uuid, 4, 'An animal is 36 mm long in an image and 12 mm long in reality. What is the magnification?', '×0.3', '×3', '×43.2', '×432', 'B', 'Divide the image length by the actual length: 36 ÷ 12 = 3.', '/questions/nst2-biology-1/q04.webp'),
    ('a7220000-0000-4000-8000-000000000005'::uuid, 5, 'Which features identify the illustrated plant cell?', 'Cell wall and vacuole', 'Nucleus and cytoplasm', 'Nucleus but no chloroplasts', 'Chloroplasts but no vacuole', 'A', 'This cell has a cell wall and a large vacuole.', '/questions/nst2-biology-1/q05.webp'),
    ('a7220000-0000-4000-8000-000000000006'::uuid, 6, 'Penicillin causes bacterial cells to burst, while tetracycline stops protein synthesis. Which structures do they affect, respectively?', 'Cell wall and ribosomes', 'Nucleus and cytoplasm', 'Ribosomes and cell wall', 'Vacuole and nucleus', 'A', 'The wall helps resist internal pressure, and ribosomes are where proteins are made.', null),
    ('a7220000-0000-4000-8000-000000000007'::uuid, 7, 'How does carbon dioxide move from Y to X?', 'Active transport', 'Diffusion', 'Osmosis', 'Transpiration', 'B', 'Carbon dioxide moves down its concentration gradient into the alveolar air.', '/questions/nst2-biology-1/q07.webp'),
    ('a7220000-0000-4000-8000-000000000008'::uuid, 8, 'When is ion diffusion into a cell fastest? Options list internal concentration, external concentration, surface area and membrane thickness.', 'High, low, large, thin', 'Low, high, small, thick', 'High, low, small, thick', 'Low, high, large, thin', 'D', 'High external concentration, a large area and a short path favour inward diffusion.', null),
    ('a7220000-0000-4000-8000-000000000009'::uuid, 9, 'Which molecule is correctly matched with its smaller units?', 'Cellulose → fatty acids', 'Fat → amino acids', 'Protein → amino acids', 'Starch → fatty acids', 'C', 'Amino acids are the building blocks of proteins.', null),
    ('a7220000-0000-4000-8000-000000000010'::uuid, 10, 'Which food test and positive result identify protein?', 'Benedict’s test → blue-black', 'Benedict’s test → purple', 'Biuret test → blue-black', 'Biuret test → purple', 'D', 'A positive biuret test appears purple or lilac.', null),
    ('a7220000-0000-4000-8000-000000000011'::uuid, 11, 'Which statement about enzymes is correct?', 'pH has no effect on their reaction rate.', 'They denature at low temperatures.', 'They are carbohydrates with specific shapes.', 'They speed up chemical reactions.', 'D', 'Enzymes are biological catalysts.', null),
    ('a7220000-0000-4000-8000-000000000012'::uuid, 12, 'Which statement about enzyme action is correct?', 'The active site fits all proteins.', 'The active site is complementary to the substrate.', 'The substrate’s active site is complementary to the product.', 'The substrate’s active site is complementary to the enzyme.', 'B', 'The substrate binds because its shape fits the enzyme’s active site.', null),
    ('a7220000-0000-4000-8000-000000000013'::uuid, 13, 'In the photosynthesis experiment, which quantities label the x-axis and y-axis, respectively?', 'Light intensity and rate of oxygen production', 'Light intensity and rate of carbon dioxide production', 'Rate of carbon dioxide production and light intensity', 'Rate of oxygen production and light intensity', 'A', 'Light intensity is the independent variable and oxygen production measures photosynthesis.', '/questions/nst2-biology-1/q13.webp'),
    ('a7220000-0000-4000-8000-000000000014'::uuid, 14, 'Which labelled leaf cell controls carbon dioxide entry?', 'A', 'B', 'C', 'D', 'D', 'D points to a guard cell, which regulates the opening of a stoma.', '/questions/nst2-biology-1/q14.webp'),
    ('a7220000-0000-4000-8000-000000000015'::uuid, 15, 'Which vitamin, role and source are correctly matched?', 'Vitamin C, strengthens bones and teeth, sugar', 'Vitamin C, resistance to disease, fish oil', 'Vitamin D, strengthens bones and teeth, fish oil', 'Vitamin D, resistance to disease, sugar', 'C', 'Fish oil provides vitamin D, which supports calcium absorption and bone health.', null),
    ('a7220000-0000-4000-8000-000000000016'::uuid, 16, 'Which ion is used to make chlorophyll?', 'Calcium', 'Iron', 'Magnesium', 'Starch', 'C', 'Magnesium is part of the chlorophyll molecule.', null),
    ('a7220000-0000-4000-8000-000000000017'::uuid, 17, 'What does the gall bladder do?', 'Produces bile', 'Produces gastric juice', 'Stores bile', 'Stores gastric juice', 'C', 'The liver produces bile and the gall bladder stores it.', null),
    ('a7220000-0000-4000-8000-000000000018'::uuid, 18, 'Which type of tooth is circled in the diagram?', 'Canine', 'Incisor', 'Molar', 'Premolar', 'A', 'Canines are pointed teeth next to the incisors.', '/questions/nst2-biology-1/q18.webp'),
    ('a7220000-0000-4000-8000-000000000019'::uuid, 19, 'Food is chemically digested in the mouth and small intestine but not in the stomach. What does it contain?', 'Fat', 'Ions', 'Protein', 'Starch', 'D', 'Amylase digests starch in the mouth and small intestine.', null),
    ('a7220000-0000-4000-8000-000000000020'::uuid, 20, 'What is present in a vascular bundle?', 'Anthers', 'Guard cells', 'Palisade cells', 'Xylem vessels', 'D', 'Vascular bundles contain xylem and phloem.', null),
    ('a7220000-0000-4000-8000-000000000021'::uuid, 21, 'What route does water take from soil to the leaf?', 'Root hair cells → root cortex → mesophyll → xylem', 'Root hair cells → root cortex → xylem → mesophyll', 'Root cortex → root hair cells → mesophyll → xylem', 'Root cortex → root hair cells → xylem → mesophyll', 'B', 'Water enters root hairs, crosses the cortex and travels through xylem to the leaf.', null),
    ('a7220000-0000-4000-8000-000000000022'::uuid, 22, 'Which methods can monitor heart activity?', 'ECG only', 'Pulse and valve sounds only', 'ECG and valve sounds only', 'ECG, pulse and valve sounds', 'D', 'All three assess aspects of heart activity.', null),
    ('a7220000-0000-4000-8000-000000000023'::uuid, 23, 'Which cell contains haemoglobin?', 'A', 'B', 'C', 'D', 'C', 'C is a red blood cell. Its haemoglobin carries oxygen.', '/questions/nst2-biology-1/q23.webp'),
    ('a7220000-0000-4000-8000-000000000024'::uuid, 24, 'Which example describes direct transmission of a pathogen?', 'Contact with contaminated air', 'Contact with contaminated blood', 'Contact with contaminated food', 'Contact with contaminated surfaces', 'B', 'Direct exposure to infected blood is transmission through a body fluid.', null),
    ('a7220000-0000-4000-8000-000000000025'::uuid, 25, 'Which label identifies the diaphragm?', 'A', 'B', 'C', 'D', 'C', 'C points to the curved muscle beneath the lungs.', '/questions/nst2-biology-1/q25.webp'),
    ('a7220000-0000-4000-8000-000000000026'::uuid, 26, 'Which is the word equation for aerobic respiration?', 'Carbon dioxide + glucose → oxygen + water', 'Carbon dioxide + water → oxygen + glucose', 'Oxygen + glucose → carbon dioxide + water', 'Oxygen + water → carbon dioxide + glucose', 'C', 'Aerobic respiration uses oxygen and glucose to produce carbon dioxide and water.', null),
    ('a7220000-0000-4000-8000-000000000027'::uuid, 27, 'Which diagram labels the urinary system correctly?', 'A', 'B', 'C', 'D', 'C', 'Ureters carry urine from kidneys to bladder. The urethra leads out of the bladder.', '/questions/nst2-biology-1/q27.webp'),
    ('a7220000-0000-4000-8000-000000000028'::uuid, 28, 'The pupils respond to different light levels. Which characteristic does this show?', 'Growth', 'Movement', 'Excretion', 'Sensitivity', 'D', 'Sensitivity is detecting and responding to a stimulus.', '/questions/nst2-biology-1/q28.webp'),
    ('a7220000-0000-4000-8000-000000000029'::uuid, 29, 'Where is insulin secreted, and what does it do to blood glucose concentration?', 'Liver, increases it', 'Liver, decreases it', 'Pancreas, increases it', 'Pancreas, decreases it', 'D', 'The pancreas secretes insulin, which lowers blood glucose concentration.', null),
    ('a7220000-0000-4000-8000-000000000030'::uuid, 30, 'Between which years did the reported number of MRSA cases change the most?', '2002 and 2003', '2003 and 2004', '2004 and 2005', '2005 and 2006', 'D', 'The line shows the biggest change from 2005 to 2006.', '/questions/nst2-biology-1/q30.webp'),
    ('a7220000-0000-4000-8000-000000000031'::uuid, 31, 'Which combination describes a typical insect-pollinated flower?', 'Anthers inside, large sticky pollen, stigma inside', 'Anthers outside, large sticky pollen, stigma inside', 'Anthers inside, small light pollen, stigma outside', 'Anthers outside, small light pollen, stigma outside', 'A', 'Sticky pollen adheres to insects that visit the flower.', null),
    ('a7220000-0000-4000-8000-000000000032'::uuid, 32, 'Which part of the female reproductive system releases egg cells?', 'Cervix', 'Ovary', 'Oviduct', 'Uterus', 'B', 'An ovary releases an egg during ovulation.', null),
    ('a7220000-0000-4000-8000-000000000033'::uuid, 33, 'Which part of a sperm cell supplies the energy for swimming?', 'Acrosome', 'Cell membrane', 'Flagellum', 'Mitochondria', 'D', 'Mitochondria supply energy through respiration.', null),
    ('a7220000-0000-4000-8000-000000000034'::uuid, 34, 'Which is a use of yeast in biotechnology?', 'Aerobic respiration to make biofuels', 'Anaerobic respiration to make bread', 'Aerobic respiration to make alcohol', 'Anaerobic respiration to make human proteins', 'B', 'Fermentation produces carbon dioxide and makes dough rise.', null),
    ('a7220000-0000-4000-8000-000000000035'::uuid, 35, 'Which uses of colour could help an animal survive? 1. Hiding from predators. 2. Hiding from prey. 3. Warning animals that it is poisonous.', '1, 2 and 3', '1 and 2 only', '2 only', '1 and 3 only', 'A', 'Colour can help animals hide, approach prey or warn predators away.', null),
    ('a7220000-0000-4000-8000-000000000036'::uuid, 36, 'Which statements describe natural selection? 1. Individuals reproduce and pass on alleles. 2. There is variation and many offspring are produced. 3. Individuals compete for resources. 4. Better-adapted individuals survive. 5. Humans choose desirable features.', '1, 2, 3 and 4', '1, 2 and 5 only', '2, 3 and 4 only', '3, 4 and 5 only', 'A', 'Natural selection involves variation, competition, survival and reproduction. Human choice is artificial selection.', null),
    ('a7220000-0000-4000-8000-000000000037'::uuid, 37, 'Which processes release carbon dioxide? 1. Combustion. 2. Decomposition. 3. Photosynthesis. 4. Respiration.', '1, 2 and 3', '1, 2 and 4', '1 and 4 only', '2 and 3 only', 'B', 'Combustion, decomposition and respiration release carbon dioxide. Photosynthesis takes it in.', null),
    ('a7220000-0000-4000-8000-000000000038'::uuid, 38, 'What are the effects of sewage pollution on river biodiversity and bacterial numbers?', 'Both decrease.', 'Biodiversity decreases and bacterial numbers increase.', 'Biodiversity increases and bacterial numbers decrease.', 'Both increase.', 'B', 'Organic matter supports bacterial growth. Reduced dissolved oxygen can decrease biodiversity.', null),
    ('a7220000-0000-4000-8000-000000000039'::uuid, 39, 'Which gases contribute to an enhanced greenhouse effect when their concentrations rise?', 'Carbon dioxide and methane', 'Methane and nitrogen', 'Nitrogen and oxygen', 'Oxygen and carbon dioxide', 'A', 'Carbon dioxide and methane are greenhouse gases.', null),
    ('a7220000-0000-4000-8000-000000000040'::uuid, 40, 'Which feature makes bacteria useful in biotechnology?', 'They reproduce rapidly.', 'They contain a nucleus.', 'They contain cytoplasm.', 'They cannot produce complex molecules.', 'A', 'Rapid reproduction allows large populations to be obtained quickly.', null)
) as q(id, position, prompt, a, b, c, d, answer, explanation, image_url)
cross join nst2_biology_target target
on conflict (id) do nothing;

-- 20261120160000_seed_kemala_nst2_latihan1_chemistry.sql
-- Cambridge IGCSE Chemistry 0620/11 (Core), May/June 2024.
-- Adapted for automatic scoring. Apply after the NST 2 catalog migration.
create temporary table nst2_chemistry_target on commit drop as
select s.id
from public.practice_sections s
join public.exam_sets e on e.id = s.exam_set_id
join public.exam_types t on t.id = e.exam_type_id
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-kemala' and t.code = 'nst-2' and e.set_number = 1 and s.slug = 'chemistry';

do $$
begin
  if (select count(*) from nst2_chemistry_target) <> 1 then
    raise exception 'Subtes Chemistry NST 2 Latihan 1 belum tersedia. Jalankan migrasi katalog NST 2.';
  end if;
end;
$$;

update public.practice_sections
set recommended_minutes = 45
where id = (select id from nst2_chemistry_target);

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, question_image_url, created_at
)
select q.id, target.id, q.prompt, q.a, q.b, q.c, q.d, '', q.answer, q.explanation,
       q.image_url, now() + q.position * interval '1 microsecond'
from (values
    ('a7230000-0000-4000-8000-000000000001'::uuid, 1, 'Sodium boils at 890 °C. What happens to its atoms as it cools from 950 °C to 900 °C?', 'They speed up and bonds form.', 'They speed up and bonds neither form nor break.', 'They slow down and bonds form.', 'They slow down and bonds neither form nor break.', 'D', 'The temperature falls but remains above the boiling point, so the gas particles move more slowly without a phase change.', null),
    ('a7230000-0000-4000-8000-000000000002'::uuid, 2, 'When do gas particles collide most frequently?', 'High pressure, high temperature', 'High pressure, low temperature', 'Low pressure, high temperature', 'Low pressure, low temperature', 'A', 'Higher pressure puts particles closer together, and higher temperature makes them move faster.', null),
    ('a7230000-0000-4000-8000-000000000003'::uuid, 3, 'Which labelled region of the diagram represents electrons?', 'A', 'B', 'C', 'D', 'B', 'Electrons are outside the nucleus, have a relative mass below 1 and have a relative charge of −1.', '/questions/nst2-chemistry-1/q03.webp'),
    ('a7230000-0000-4000-8000-000000000004'::uuid, 4, 'W melts at 801 °C and conducts when molten. X melts at −182 °C and does not conduct. Y melts at 840 °C and conducts when solid. Z melts at 501 °C and conducts when molten. Which are ionic?', 'W, X and Y', 'W and Y only', 'W and Z', 'X and Z', 'C', 'W and Z show the characteristic combination of relatively high melting points and conductivity when molten.', null),
    ('a7230000-0000-4000-8000-000000000005'::uuid, 5, 'Which change is correctly matched to the resulting ion and charge?', 'Loss of two electrons → cation, 2−', 'Loss of one electron → anion, 1−', 'Gain of three electrons → anion, 3−', 'Gain of one electron → cation, 1−', 'C', 'Gaining three negatively charged electrons gives a 3− anion.', null),
    ('a7230000-0000-4000-8000-000000000006'::uuid, 6, 'Which molecule contains four shared pairs of electrons?', 'Ammonia, NH₃', 'Hydrogen chloride, HCl', 'Methane, CH₄', 'Water, H₂O', 'C', 'Methane has four single C–H bonds, each containing one shared electron pair.', null),
    ('a7230000-0000-4000-8000-000000000007'::uuid, 7, 'Which substance has a giant covalent structure?', 'Sodium chloride', 'Sodium', 'Ethane', 'Diamond', 'D', 'Carbon atoms in diamond form a continuous covalent network.', null),
    ('a7230000-0000-4000-8000-000000000008'::uuid, 8, 'Which equation balances the reduction of iron(III) oxide by carbon monoxide?', 'Fe₂O₃ + 2CO → 2Fe + 2CO₂', 'Fe₂O₃ + 3CO → 2Fe + 3CO₂', '2Fe₂O₃ + 6CO → 2Fe + 6CO₂', '2Fe₂O₃ + 3CO → 4Fe + 3CO₂', 'B', 'The balanced equation has two iron atoms, three carbon atoms and six oxygen atoms on each side.', null),
    ('a7230000-0000-4000-8000-000000000009'::uuid, 9, 'For Mg + 2HCl → MgCl₂ + H₂, what mass of MgCl₂ forms from 48.0 g of Mg and excess acid? Use Aᵣ(Mg) = 24 and Aᵣ(Cl) = 35.5.', '23.8 g', '47.5 g', '95.0 g', '190 g', 'D', '48.0 g is 2 mol of magnesium, forming 2 mol of MgCl₂. Its molar mass is 95.0 g/mol.', null),
    ('a7230000-0000-4000-8000-000000000010'::uuid, 10, 'Which statements are correct? 1. Electrolysis of dilute sulfuric acid produces colourless gases. 2. Molten lead(II) bromide can be electrolysed. 3. Lead forms at the positive electrode. 4. Sulfate ions are produced at the negative electrode.', '1 and 2', '1 and 3', '2 and 3', '3 and 4', 'A', 'Dilute acid gives hydrogen and oxygen, and molten lead bromide contains mobile ions. Lead forms at the negative electrode.', null),
    ('a7230000-0000-4000-8000-000000000011'::uuid, 11, 'Which statements about a hydrogen–oxygen fuel cell are correct? 1. Its main useful output is heat. 2. The reaction is redox. 3. It produces an acidic gas. 4. Water is its only chemical product.', '1 and 3', '1 and 4', '2 and 3', '2 and 4', 'D', 'A fuel cell generates electrical energy through a redox reaction. Water is the chemical product.', null),
    ('a7230000-0000-4000-8000-000000000012'::uuid, 12, 'What happens in an endothermic reaction?', 'Energy moves from surroundings to the mixture, whose temperature falls.', 'Energy moves from surroundings to the mixture, whose temperature rises.', 'Energy moves to surroundings, and the mixture cools.', 'Energy moves to surroundings, and the mixture warms.', 'A', 'The reaction absorbs thermal energy from its surroundings, so the mixture cools.', null),
    ('a7230000-0000-4000-8000-000000000013'::uuid, 13, 'Which particle diagram represents a chemical change?', 'A', 'B', 'C', 'D', 'B', 'In B, atoms rearrange into new molecules made of both types of atom.', '/questions/nst2-chemistry-1/q13.webp'),
    ('a7230000-0000-4000-8000-000000000014'::uuid, 14, 'Equal portions of calcium carbonate react with hydrochloric acid. Which combination of added water and temperature gives the shortest reaction time?', '10 cm³, 30 °C', '10 cm³, 50 °C', '40 cm³, 30 °C', '40 cm³, 50 °C', 'B', 'Less added water means less dilution, and higher temperature increases the reaction rate.', null),
    ('a7230000-0000-4000-8000-000000000015'::uuid, 15, 'Use the graph to assess these statements. 1. The rate is fastest from 0 to 30 s. 2. The maximum hydrogen volume is 22 cm³. 3. At 40 s, 20 cm³ of hydrogen has formed.', '1 and 2 only', '1 and 3 only', '2 and 3 only', '1, 2 and 3', 'A', 'The graph is steepest early and levels off at 22 cm³. At 40 s the volume is below 20 cm³.', '/questions/nst2-chemistry-1/q15.webp'),
    ('a7230000-0000-4000-8000-000000000016'::uuid, 16, 'What happens when water is added to anhydrous copper(II) sulfate?', 'Energy is absorbed, blue to white.', 'Energy is absorbed, white to blue.', 'Energy is released, blue to white.', 'Energy is released, white to blue.', 'D', 'Hydration is exothermic and forms blue hydrated copper(II) sulfate from the white anhydrous solid.', null),
    ('a7230000-0000-4000-8000-000000000017'::uuid, 17, 'Which equation shows oxidation?', 'CaCO₃ → CaO + CO₂', '4FeO + O₂ → 2Fe₂O₃', '2NO₂ → N₂O₄', '2P₂O₅ → P₄O₁₀', 'B', 'Iron(II) oxide gains oxygen and the iron oxidation state increases.', null),
    ('a7230000-0000-4000-8000-000000000018'::uuid, 18, 'Why can ammonium nitrate fertiliser become less effective when applied immediately after calcium hydroxide?', 'Ammonia gas escapes, removing nitrogen.', 'An acid makes the soil acidic again.', 'Nitrogen gas escapes, removing nitrogen.', 'The fertiliser becomes too strong.', 'A', 'Ammonium ions react with the alkali to release ammonia, which can escape.', null),
    ('a7230000-0000-4000-8000-000000000019'::uuid, 19, 'Which statement about sodium oxide or nitrogen dioxide is correct?', 'Nitrogen dioxide is a solid at room temperature.', 'Nitrogen dioxide is acidic.', 'Sodium oxide has a lower melting point than nitrogen dioxide.', 'Sodium oxide is covalently bonded.', 'B', 'Nitrogen dioxide is an acidic oxide, while sodium oxide is ionic and basic.', null),
    ('a7230000-0000-4000-8000-000000000020'::uuid, 20, 'Which reagent is used with dilute sulfuric acid in a titration to prepare a pure soluble sulfate?', 'Copper(II) oxide', 'Magnesium', 'Sodium hydroxide', 'Zinc carbonate', 'C', 'Sodium hydroxide is a soluble alkali that can be titrated against sulfuric acid.', null),
    ('a7230000-0000-4000-8000-000000000021'::uuid, 21, 'Which statements about the periodic table are correct?', 'Elements in the same group have similar chemical properties, and metals are mainly on the left.', 'Elements in the same group have similar chemical properties, and metals are mainly on the right.', 'Elements in the same period have similar chemical properties, and metals are mainly on the left.', 'Elements in the same period have similar chemical properties, and metals are mainly on the right.', 'A', 'Group members have similar chemical behaviour, and metals occupy the left and centre of the table.', null),
    ('a7230000-0000-4000-8000-000000000022'::uuid, 22, 'Lithium melts at 181 °C and has density 0.53 g/cm³. Sodium melts at 98 °C and has density 0.97 g/cm³. Which pair best fits rubidium farther down Group I?', '39 °C, 0.38 g/cm³', '39 °C, 1.53 g/cm³', '253 °C, 0.38 g/cm³', '253 °C, 1.53 g/cm³', 'B', 'Rubidium has a lower melting point and a higher density than sodium.', null),
    ('a7230000-0000-4000-8000-000000000023'::uuid, 23, 'Which description best fits a transition element?', 'A dull grey metal that only forms white compounds', 'A dense, high-melting metal used as a catalyst', 'A low-density, high-melting metal that reacts with steam to form hydrogen', 'A soft, shiny metal that reacts vigorously with water', 'B', 'High density, a high melting point and catalytic activity are typical transition-metal properties.', null),
    ('a7230000-0000-4000-8000-000000000024'::uuid, 24, 'Which description matches helium, neon and argon?', 'Reactive, monatomic, incomplete outer shell', 'Unreactive, diatomic, complete outer shell', 'Unreactive, diatomic, incomplete outer shell', 'Unreactive, monatomic, complete outer shell', 'D', 'The noble gases have full outer shells and exist as individual atoms.', '/questions/nst2-chemistry-1/q24.webp'),
    ('a7230000-0000-4000-8000-000000000025'::uuid, 25, 'A shiny silver-coloured solid conducts heat and electricity well. What could it be?', 'An ionic compound or a metallic element', 'A metallic element or a non-metallic element', 'An alloy or a metallic element', 'An alloy or a non-metallic element', 'C', 'Metallic elements and alloys typically have these properties.', null),
    ('a7230000-0000-4000-8000-000000000026'::uuid, 26, 'Which pairs can be used to produce alloys? 1. Magnesium and aluminium. 2. Nitrogen and oxygen. 3. Iron and carbon. 4. Copper and zinc.', '1, 3 and 4', '1 and 2', '2 and 3', '4 only', 'A', 'Magnesium and aluminium form alloys, iron and carbon form steel, and copper and zinc form brass.', null),
    ('a7230000-0000-4000-8000-000000000027'::uuid, 27, 'L releases hydrogen with dilute hydrochloric acid only. M releases hydrogen with both acid and cold water. N reacts with neither. What is the order from least to most reactive?', 'L, N, M', 'M, L, N', 'N, L, M', 'N, M, L', 'C', 'N shows no reaction, L reacts with acid only and M reacts even with cold water.', null),
    ('a7230000-0000-4000-8000-000000000028'::uuid, 28, 'Which process produces carbon dioxide?', 'Cracking large hydrocarbon molecules', 'Photosynthesis', 'Reacting a base with a carbonate', 'Thermally decomposing calcium carbonate', 'D', 'Calcium carbonate decomposes to calcium oxide and carbon dioxide.', null),
    ('a7230000-0000-4000-8000-000000000029'::uuid, 29, 'A sample contains 99% nitrogen and oxygen in the proportions found in dry air, plus 0.9% of one gas and 0.1% of a gas that turns limewater milky. Which composition fits?', '78% nitrogen, 21% oxygen, 0.9% argon, 0.1% carbon dioxide', '78% nitrogen, 21% oxygen, 0.9% carbon dioxide, 0.1% argon', '78% oxygen, 21% nitrogen, 0.9% argon, 0.1% carbon dioxide', '78% oxygen, 21% nitrogen, 0.9% carbon dioxide, 0.1% argon', 'A', 'Nitrogen and oxygen make up most of dry air, and carbon dioxide turns limewater milky.', null),
    ('a7230000-0000-4000-8000-000000000030'::uuid, 30, 'Which substance supplies two of the three elements in NPK fertilisers?', 'Ammonium chloride', 'Calcium hydroxide', 'Potassium nitrate', 'Sodium phosphate', 'C', 'Potassium nitrate supplies potassium and nitrogen.', null),
    ('a7230000-0000-4000-8000-000000000031'::uuid, 31, 'Which statement about sulfur is correct?', 'Burning sulfur produces a substance that contributes to acid rain.', 'Heating limestone produces sulfur.', 'Sulfur compounds make up about 1% of unpolluted air.', 'Sulfur is a halogen.', 'A', 'Burning sulfur produces sulfur dioxide, a contributor to acid rain.', null),
    ('a7230000-0000-4000-8000-000000000032'::uuid, 32, 'Which two are adverse effects of particulates in air? 1. Acid rain. 2. Cancer. 3. Photochemical smog. 4. Respiratory problems.', '1 and 3', '1 and 4', '2 and 3', '2 and 4', 'D', 'Fine particles can damage the respiratory system and increase cancer risk.', null),
    ('a7230000-0000-4000-8000-000000000033'::uuid, 33, 'Which molecular formula belongs to the alkane homologous series?', 'C₂H₄', 'C₃H₆', 'C₄H₈', 'C₅H₁₂', 'D', 'Alkanes follow CₙH₂ₙ₊₂, so five carbon atoms correspond to twelve hydrogen atoms.', null),
    ('a7230000-0000-4000-8000-000000000034'::uuid, 34, 'Which statement about ethane is correct?', 'It rapidly decolourises aqueous bromine.', 'It does not burn.', 'It forms long-chain addition polymers.', 'It contains only single bonds.', 'D', 'Ethane is a saturated hydrocarbon and contains only single bonds.', null),
    ('a7230000-0000-4000-8000-000000000035'::uuid, 35, 'Which raw material is fermented to make ethanol?', 'Carbon dioxide', 'Ethene', 'Glucose', 'Natural gas', 'C', 'Fermentation converts glucose into ethanol and carbon dioxide.', null),
    ('a7230000-0000-4000-8000-000000000036'::uuid, 36, 'Which statement about ethanoic acid is correct?', 'It contains a –COOH group.', 'Its pH is above 7.', 'It reacts with sodium carbonate to produce hydrogen.', 'It reacts with copper to produce copper(II) ethanoate.', 'A', 'Ethanoic acid is a carboxylic acid and contains the –COOH group.', null),
    ('a7230000-0000-4000-8000-000000000037'::uuid, 37, 'Why can disposing of plastic waste cause environmental problems?', 'Burning plastic can release toxic gases.', 'Plastic waste contains many small molecules.', 'Plastic waste rapidly dissolves in the oceans.', 'Plastic waste reacts with acids and bases.', 'A', 'Incinerating some plastics can release harmful gases if emissions are not controlled.', null),
    ('a7230000-0000-4000-8000-000000000038'::uuid, 38, 'What does the chromatogram show about substance X?', 'It is a mixture of P, Q and S.', 'It contains P and S only.', 'It contains P, S and an unknown substance.', 'It is a mixture of Q, R and S.', 'C', 'Two spots in X match P and S. The third spot matches none of the known samples.', '/questions/nst2-chemistry-1/q38.webp'),
    ('a7230000-0000-4000-8000-000000000039'::uuid, 39, 'Which method separates copper from copper(II) oxide? Both are insoluble in water, but copper(II) oxide reacts with dilute hydrochloric acid.', 'Add water, then filter.', 'Add water, then crystallise.', 'React with dilute hydrochloric acid, then filter.', 'React with dilute hydrochloric acid, then crystallise.', 'C', 'The acid converts the oxide to a soluble salt. Unreacted copper remains on the filter.', null),
    ('a7230000-0000-4000-8000-000000000040'::uuid, 40, 'A salt solution gives a green precipitate insoluble in excess sodium hydroxide. A separate portion gives a white precipitate with acidified barium nitrate. Which salt is present?', 'Copper(II) chloride', 'Copper(II) sulfate', 'Iron(II) chloride', 'Iron(II) sulfate', 'D', 'The green precipitate indicates iron(II) ions, and the white barium sulfate precipitate indicates sulfate ions.', null)
) as q(id, position, prompt, a, b, c, d, answer, explanation, image_url)
cross join nst2_chemistry_target target
on conflict (id) do nothing;

-- 20261120170000_seed_kemala_nst2_latihan1_physics.sql
-- Cambridge IGCSE Physics 0625/11 (Core), May/June 2024.
-- Adapted for automatic scoring. Apply after the NST 2 catalog migration.
create temporary table nst2_physics_target on commit drop as
select s.id
from public.practice_sections s
join public.exam_sets e on e.id = s.exam_set_id
join public.exam_types t on t.id = e.exam_type_id
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-kemala' and t.code = 'nst-2' and e.set_number = 1 and s.slug = 'physics';

do $$
begin
  if (select count(*) from nst2_physics_target) <> 1 then
    raise exception 'Subtes Physics NST 2 Latihan 1 belum tersedia. Jalankan migrasi katalog NST 2.';
  end if;
end;
$$;

update public.practice_sections
set recommended_minutes = 45
where id = (select id from nst2_physics_target);

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, question_image_url, created_at
)
select q.id, target.id, q.prompt, q.a, q.b, q.c, q.d, '', q.answer, q.explanation,
       q.image_url, now() + q.position * interval '1 microsecond'
from (values
    ('a7240000-0000-4000-8000-000000000001'::uuid, 1, 'What is the length of the feather shown on the ruler?', '19 mm', '29 mm', '19 cm', '29 cm', 'A', 'Subtract the scale reading at one end from the reading at the other: 29 − 10 = 19 mm.', '/questions/nst2-physics-1/q01.webp'),
    ('a7240000-0000-4000-8000-000000000002'::uuid, 2, 'Identical springs carry objects X and Y. How do their masses and weights compare?', 'Same mass, same weight', 'Same mass, X weighs less', 'X has less mass, same weight', 'X has less mass and weighs less', 'D', 'The spring holding Y stretches more, so Y has greater weight and, in the same gravitational field, greater mass.', '/questions/nst2-physics-1/q02.webp'),
    ('a7240000-0000-4000-8000-000000000003'::uuid, 3, 'A bottle holds 750 cm³ of oil. The full bottle has a mass of 650 g and the empty bottle 50 g. What is the density of the oil?', '0.80 g/cm³', '0.93 g/cm³', '1.1 g/cm³', '1.3 g/cm³', 'A', 'The oil has a mass of 600 g. Its density is 600 ÷ 750 = 0.80 g/cm³.', '/questions/nst2-physics-1/q03.webp'),
    ('a7240000-0000-4000-8000-000000000004'::uuid, 4, 'A spring has an unstretched length of 15.0 cm and a loaded length of 16.4 cm. Use the graph to find the load.', '0.55 N', '0.67 N', '3.5 N', '4.1 N', 'C', 'The extension is 1.4 cm. The graph gives a load of 3.5 N.', '/questions/nst2-physics-1/q04.webp'),
    ('a7240000-0000-4000-8000-000000000005'::uuid, 5, 'Which item is not needed to find the centre of gravity of the piece of card?', 'Pencil', 'Pin', 'Weight on a thin string', 'Stopwatch', 'D', 'Suspend the card from two positions and mark the vertical lines using a plumb line. No timing is needed.', '/questions/nst2-physics-1/q05.webp'),
    ('a7240000-0000-4000-8000-000000000006'::uuid, 6, 'What happens to the energy stores as a cyclist brakes to a stop?', 'The bicycle’s kinetic energy decreases and the brakes’ chemical energy increases.', 'The bicycle’s kinetic energy decreases and the brakes’ thermal energy increases.', 'The brakes’ thermal energy decreases and the bicycle’s kinetic energy increases.', 'The brakes’ thermal energy decreases and the bicycle’s chemical energy increases.', 'B', 'Friction transfers energy from the moving bicycle to the thermal store of the brakes and surroundings.', null),
    ('a7240000-0000-4000-8000-000000000007'::uuid, 7, 'A horizontal force of 40 N pushes a box 4.0 m in 3.0 s. What is the power?', '3.3 W', '30 W', '53 W', '480 W', 'C', 'Work is 40 × 4.0 = 160 J. Power is 160 ÷ 3.0 ≈ 53 W.', '/questions/nst2-physics-1/q07.webp'),
    ('a7240000-0000-4000-8000-000000000008'::uuid, 8, 'Four submarines move down in water of constant density as shown. Which have the least and greatest pressure increases, respectively?', 'P and Q; R and S', 'P and Q; R only', 'P only; R and S', 'P only; R only', 'A', 'Pressure change depends on the change in depth. P and Q descend 20 m, while R and S descend 40 m.', '/questions/nst2-physics-1/q08.webp'),
    ('a7240000-0000-4000-8000-000000000009'::uuid, 9, 'Which processes both change a liquid into a gas? 1. Boiling. 2. Solidification. 3. Condensation. 4. Evaporation.', '1 and 3', '1 and 4', '2 and 3', '2 and 4', 'B', 'Both boiling and evaporation turn liquid into gas.', null),
    ('a7240000-0000-4000-8000-000000000010'::uuid, 10, 'Why do the smoke particles in the diagram move randomly?', 'Collisions with air particles', 'They are less dense than air.', 'Convection currents', 'They gain energy from light.', 'A', 'Uneven collisions with moving air molecules cause Brownian motion.', '/questions/nst2-physics-1/q10.webp'),
    ('a7240000-0000-4000-8000-000000000011'::uuid, 11, 'How do you convert a temperature in degrees Celsius to kelvin for this calculation?', 'Add 273.', 'Divide by 273.', 'Multiply by 273.', 'Subtract 273.', 'A', 'The kelvin scale has the same size steps and a different zero point, so T ≈ t + 273.', null),
    ('a7240000-0000-4000-8000-000000000012'::uuid, 12, 'Air is heated in the cylinder shown, causing its frictionless piston to move outward against a constant external pressure. What changes?', 'Temperature and volume increase at constant pressure.', 'Temperature and pressure increase at constant volume.', 'Temperature, volume and pressure all increase.', 'Volume and pressure increase at constant temperature.', 'A', 'The freely moving piston allows the warmer gas to expand while balancing the same external pressure.', '/questions/nst2-physics-1/q12.webp'),
    ('a7240000-0000-4000-8000-000000000013'::uuid, 13, 'What increases as a copper block is heated?', 'Number of atoms', 'Melting point', 'Internal energy', 'Density', 'C', 'Heating transfers energy to the block’s internal store.', null),
    ('a7240000-0000-4000-8000-000000000014'::uuid, 14, 'Which process cools a liquid as more energetic molecules escape from its surface?', 'Boiling', 'Brownian motion', 'Condensation', 'Evaporation', 'D', 'During evaporation, escaping molecules carry energy away from the liquid surface.', null),
    ('a7240000-0000-4000-8000-000000000015'::uuid, 15, 'In which situation is radiation the main method of energy transfer?', 'Heating water on a camping stove', 'Energy reaching Earth from the Sun', 'A convection heater warming a room', 'A glider gaining height in a thermal current', 'B', 'Electromagnetic radiation carries energy across the vacuum between the Sun and Earth.', null),
    ('a7240000-0000-4000-8000-000000000016'::uuid, 16, 'Using x and y on the diagram, what are the wavelength and amplitude, respectively?', 'x and y', 'y and x', 'x and y/2', 'x/4 and y/2', 'D', 'The distance x spans four wavelengths and y is the full peak-to-trough height.', '/questions/nst2-physics-1/q16.webp'),
    ('a7240000-0000-4000-8000-000000000017'::uuid, 17, 'Which description fits a seismic P-wave?', 'Longitudinal, vibration parallel to propagation', 'Longitudinal, vibration perpendicular to propagation', 'Transverse, vibration parallel to propagation', 'Transverse, vibration perpendicular to propagation', 'A', 'P-waves are compressional waves, with motion parallel to their direction of travel.', null),
    ('a7240000-0000-4000-8000-000000000018'::uuid, 18, 'Which diagram shows diffraction?', 'A', 'B', 'C', 'D', 'D', 'In D, straight wavefronts pass through a narrow gap and spread out as curved wavefronts.', '/questions/nst2-physics-1/q18.webp'),
    ('a7240000-0000-4000-8000-000000000019'::uuid, 19, 'Light travels from glass towards air. What happens when the angle of incidence exceeds the critical angle?', 'Refraction at 90°', 'Both reflection and refraction', 'Refraction only', 'Reflection within the glass only', 'D', 'At angles above the critical angle, total internal reflection occurs.', '/questions/nst2-physics-1/q19.webp'),
    ('a7240000-0000-4000-8000-000000000020'::uuid, 20, 'Red light has frequency 430 × 10¹² Hz and wavelength 700 × 10⁻⁹ m. Which pair could describe blue light?', '190 × 10¹² Hz and 450 × 10⁻⁹ m', '190 × 10¹² Hz and 950 × 10⁻⁹ m', '670 × 10¹² Hz and 450 × 10⁻⁹ m', '670 × 10¹² Hz and 950 × 10⁻⁹ m', 'C', 'Blue light has a higher frequency and shorter wavelength than red light, with fλ about 3 × 10⁸ m/s.', null),
    ('a7240000-0000-4000-8000-000000000021'::uuid, 21, 'Which pair shows an infrared use and a harmful effect of excessive exposure?', 'Cancer detection and mutations', 'Intruder alarms and skin burns', 'Fake banknote detection and cell damage', 'Thermal imaging and internal heating of body cells', 'B', 'Infrared detectors can be used in alarms. Intense infrared can heat and burn skin.', null),
    ('a7240000-0000-4000-8000-000000000022'::uuid, 22, 'Which animal’s hearing range most closely resembles the typical human range, about 20 to 20,000 Hz?', 'Turtle, 20–1,000 Hz', 'Mouse, 1,000–1,000,000 Hz', 'Moth, 20,000–300,000 Hz', 'Elephant, 16–12,000 Hz', 'D', 'The elephant range overlaps most of the normal human range among these choices.', null),
    ('a7240000-0000-4000-8000-000000000023'::uuid, 23, 'Which description of ultrasound travelling through air is correct?', 'Longitudinal, above 20,000 Hz', 'Longitudinal, below 20 Hz', 'Transverse, above 20,000 Hz', 'Transverse, below 20 Hz', 'A', 'Ultrasound is sound above 20 kHz. Sound in air is longitudinal.', null),
    ('a7240000-0000-4000-8000-000000000024'::uuid, 24, 'Which diagram correctly shows the magnetic field around a bar magnet?', 'A', 'B', 'C', 'D', 'A', 'Outside the magnet, the field lines leave the north pole and enter the south pole.', '/questions/nst2-physics-1/q24.webp'),
    ('a7240000-0000-4000-8000-000000000025'::uuid, 25, 'Which material conducts electricity well?', 'Glass', 'Copper', 'Rubber', 'Wood', 'B', 'Copper is a metal with mobile electrons.', null),
    ('a7240000-0000-4000-8000-000000000026'::uuid, 26, 'What is electric current, and how should an ammeter be connected to measure it through a resistor?', 'Flow of charge, in parallel', 'Flow of charge, in series', 'Flow of voltage, in parallel', 'Flow of voltage, in series', 'B', 'Current is the flow of charge. A series ammeter carries the same current as the resistor.', null),
    ('a7240000-0000-4000-8000-000000000027'::uuid, 27, 'What is the unit of potential difference?', 'Ampere (A)', 'Joule (J)', 'Ohm (Ω)', 'Volt (V)', 'D', 'Potential difference is measured in volts.', null),
    ('a7240000-0000-4000-8000-000000000028'::uuid, 28, 'Which three switches must be closed for the heater to work?', 'S₁, S₂ and S₃', 'S₁, S₂ and S₄', 'S₁, S₃ and S₄', 'S₂, S₃ and S₄', 'B', 'S₁ and S₄ complete the main circuit, and S₂ completes the heater branch.', '/questions/nst2-physics-1/q28.webp'),
    ('a7240000-0000-4000-8000-000000000029'::uuid, 29, 'Why is the metal case of an electrical appliance earthed?', 'To complete the normal operating circuit', 'To keep its cables dry', 'To stop its cables overheating', 'To protect the user from electric shock', 'D', 'Earthing provides a low-resistance path for fault current if the case becomes live.', null),
    ('a7240000-0000-4000-8000-000000000030'::uuid, 30, 'A magnet moves into a coil. Which factor does not affect the magnitude of the induced e.m.f.?', 'Number of turns per unit length', 'Polarity of the magnet', 'Speed of the magnet', 'Strength of the magnet', 'B', 'Reversing the polarity reverses the induced voltage direction without changing its magnitude for the same motion.', '/questions/nst2-physics-1/q30.webp'),
    ('a7240000-0000-4000-8000-000000000031'::uuid, 31, 'Which set of supplied items is essential for the simple d.c. motor in this question?', 'Ammeter, battery and resistor', 'Ammeter, coil and voltmeter', 'Battery, coil and magnets', 'Magnets, resistor and voltmeter', 'C', 'The battery supplies current to the coil, which experiences a turning effect in the magnetic field.', null),
    ('a7240000-0000-4000-8000-000000000032'::uuid, 32, 'What are the charges of the nucleus and orbiting electrons, respectively?', 'Negative and negative', 'Negative and positive', 'Positive and negative', 'Positive and positive', 'C', 'Protons give the nucleus a positive charge. Electrons are negatively charged.', null),
    ('a7240000-0000-4000-8000-000000000033'::uuid, 33, 'What are the relative charges of a proton and a neutron, respectively?', '+1 and −1', '+1 and 0', '−1 and +1', '−1 and 0', 'B', 'A proton has charge +1, and a neutron is neutral.', null),
    ('a7240000-0000-4000-8000-000000000034'::uuid, 34, 'What happens to the nucleus of a radioactive radon atom after alpha emission?', 'It becomes a radon isotope with fewer neutrons.', 'It becomes a radon isotope with more neutrons.', 'It becomes an element with a higher proton number.', 'It becomes an element with a lower proton number.', 'D', 'An alpha particle contains two protons, so emission reduces the proton number by two.', null),
    ('a7240000-0000-4000-8000-000000000035'::uuid, 35, 'Strontium-90 has atomic number 38. Which statement is correct?', 'Its nucleus has 38 neutrons.', 'Its nucleus has 52 neutrons.', 'Its nucleus has 90 electrons.', 'Its nucleus has 90 neutrons.', 'B', 'Neutron number equals mass number minus proton number: 90 − 38 = 52.', null),
    ('a7240000-0000-4000-8000-000000000036'::uuid, 36, 'Which of these materials is best for lining a storage box to reduce escaping radiation?', 'Aluminium', 'Lead', 'Paper', 'Plastic', 'B', 'Dense lead attenuates penetrating radiation more effectively than the other listed materials.', null),
    ('a7240000-0000-4000-8000-000000000037'::uuid, 37, 'Which annual pattern is explained by Earth’s orbit around the Sun together with its axial tilt?', 'Day and night', 'The phases of the Moon', 'The seasons', 'The daily apparent motion of the Sun', 'C', 'As Earth orbits, its tilted axis changes the sunlight received by each hemisphere over the year.', null),
    ('a7240000-0000-4000-8000-000000000038'::uuid, 38, 'Venus and Earth orbit at radii 110 × 10⁶ km and 150 × 10⁶ km. When closest, how long does light take to travel between them at 0.30 × 10⁶ km/s?', '130 s', '370 s', '500 s', '870 s', 'A', 'The closest separation is 40 × 10⁶ km. Dividing by the speed gives about 133 s, closest to 130 s.', '/questions/nst2-physics-1/q38.webp'),
    ('a7240000-0000-4000-8000-000000000039'::uuid, 39, 'Which three types of radiation are the main components of sunlight in this question?', 'Infrared, radio and ultraviolet', 'Infrared, visible and ultraviolet', 'Microwaves, visible and X-rays', 'Radio, X-rays and ultraviolet', 'B', 'Most solar radiation is in infrared and visible wavelengths, with a smaller ultraviolet component.', null),
    ('a7240000-0000-4000-8000-000000000040'::uuid, 40, 'What is a light-year?', 'The time light takes to travel 1 km', 'The time light takes to travel from the Sun to Earth', 'The distance light travels in space in one year', 'The distance light travels from the Sun to Earth', 'C', 'A light-year is a unit of distance equal to the distance light travels in vacuum in one year.', null)
) as q(id, position, prompt, a, b, c, d, answer, explanation, image_url)
cross join nst2_physics_target target
on conflict (id) do nothing;

-- 20261121100000_seed_kemala_nst2_latihan2.sql
-- NST 2 Latihan 2: Cambridge IGCSE May/June 2024 Extended papers.
-- Sources: Mathematics 0580/21, Biology 0610/21, Chemistry 0620/21, Physics 0625/21.
-- Physics question 14 was discounted in the published mark scheme.
create temporary table nst2_latihan2_type on commit drop as
select t.id
from public.exam_types t
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-kemala' and t.code = 'nst-2';

do $$
begin
  if (select count(*) from nst2_latihan2_type) <> 1 then
    raise exception 'Katalog NST 2 belum tersedia. Jalankan migrasi NST 2 Latihan 1 terlebih dahulu.';
  end if;
end;
$$;

insert into public.exam_sets (exam_type_id, set_number, code, title, description, sort_order)
select id, 2, 'latihan-2', 'NST 2 Latihan 2', 'Latihan kedua untuk NST 2.', 2
from nst2_latihan2_type
on conflict (exam_type_id, set_number) do nothing;

create temporary table nst2_latihan2_set on commit drop as
select e.id
from public.exam_sets e
join nst2_latihan2_type t on t.id = e.exam_type_id
where e.set_number = 2;

insert into public.practice_sections (
  exam_set_id, slug, title, description, order_index, recommended_minutes
)
select target.id, section.slug, section.title, section.description, section.position, section.minutes
from nst2_latihan2_set target
cross join (values
  ('english', 'English Test', 'Reading comprehension dan analisis tugas menulis.', 1, 45),
  ('math', 'Math Test', 'Latihan matematika.', 2, 90),
  ('biology', 'Biology Test', 'Latihan biologi.', 3, 45),
  ('chemistry', 'Chemistry Test', 'Latihan kimia.', 4, 45),
  ('physics', 'Physics Test', 'Latihan fisika.', 5, 45)
) as section(slug, title, description, position, minutes)
on conflict (exam_set_id, slug) where exam_set_id is not null do nothing;

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, question_image_url, created_at
)
select q.id, s.id, q.prompt, q.a, q.b, q.c, q.d, '', q.answer, q.explanation,
       q.image_url, now() + q.position * interval '1 microsecond'
from (values
    ('biology', 'a7260000-0000-4000-8000-000000000001'::uuid, 1, 'A person touches a hot object and rapidly moves their hand away from the hot object.
Which characteristic of living organisms is this an example of?', 'excretion', 'growth', 'reproduction', 'sensitivity', 'D', 'Withdrawing from heat shows sensitivity to a stimulus.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000002'::uuid, 2, 'Which types of organisms are used in genetic modification because they have plasmids?', 'arachnids', 'bacteria', 'myriapods', 'ferns', 'B', 'Bacteria commonly contain plasmids, which are small DNA molecules.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000003'::uuid, 3, 'Question 3. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Cytoplasm and a cell membrane are shared by all cells in this question. Cell walls and chloroplasts are not universal.', '/questions/nst2-biology-2/q03.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000004'::uuid, 4, 'Question 4. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Magnification is image size divided by actual size: 20 ÷ 0.008 = 2500.', '/questions/nst2-biology-2/q04.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000005'::uuid, 5, 'Question 5. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Water enters the cells in distilled water and dilute sucrose, making them turgid. It leaves in concentrated sucrose, causing plasmolysis.', '/questions/nst2-biology-2/q05.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000006'::uuid, 6, 'Which process requires energy from respiration?', 'active transport', 'diffusion', 'osmosis', 'transpiration', 'A', 'Active transport uses energy to move substances against a concentration gradient.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000007'::uuid, 7, 'Question 7. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Apply complementary DNA base pairing: A pairs with T and C pairs with G.', '/questions/nst2-biology-2/q07.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000008'::uuid, 8, 'A test was performed on a food substance. A positive result was shown by a colour change to
blue-black.
What solution was used for the test?', 'biuret solution', 'DCPIP solution', 'iodine solution', 'Benedict’s solution', 'C', 'Iodine solution turns blue-black in the presence of starch.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000009'::uuid, 9, 'Question 9. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'A fall in pH indicates fatty acids being released when lipase breaks down fat.', '/questions/nst2-biology-2/q09.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000010'::uuid, 10, 'Question 10. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Moving the lamp closer increases light intensity. Oxygen production is used to estimate the photosynthesis rate.', '/questions/nst2-biology-2/q10.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000011'::uuid, 11, 'Question 11. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Photosynthesis takes place in the cells containing chloroplasts, including the leaf’s palisade and spongy mesophyll.', '/questions/nst2-biology-2/q11.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000012'::uuid, 12, 'Question 12. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'The gall bladder stores bile made by the liver.', '/questions/nst2-biology-2/q12.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000013'::uuid, 13, 'Question 13. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Villi increase the surface area available for nutrient absorption.', '/questions/nst2-biology-2/q13.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000014'::uuid, 14, 'Question 14. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Starch is broken down to smaller sugars in the mouth and then to simple sugars in the small intestine.', '/questions/nst2-biology-2/q14.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000015'::uuid, 15, 'Question 15. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Lipase and maltase act in the small intestine, where trypsin works under alkaline conditions.', '/questions/nst2-biology-2/q15.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000016'::uuid, 16, 'Which substance found in a healthy diet helps to prevent constipation?', 'fat', 'fibre', 'minerals', 'vitamins', 'B', 'Dietary fibre adds bulk and helps food move through the gut.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000017'::uuid, 17, 'When is the transpiration rate of a well-watered plant highest?', 'on a cool, dry, windy day', 'on a cool, wet, windy day', 'on a hot, dry, windy day', 'on a hot, wet, windy day', 'C', 'Hot, dry and windy conditions increase the rate of water loss from leaves.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000018'::uuid, 18, 'Which statement is correct for a flowering plant during photosynthesis?', 'The flowers, fruits, leaves and roots are all sources of sucrose.', 'The fruits are a source of sucrose and the flowers are a sink.', 'The leaves are a source of sucrose and the fruits are a sink.', 'The roots are a source of sucrose and the leaves are a sink.', 'C', 'Photosynthesising leaves are a source of sucrose, which can be transported to other parts of the plant.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000019'::uuid, 19, 'Question 19. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Double circulation separates oxygenated and deoxygenated blood and supports oxygen delivery to tissues.', '/questions/nst2-biology-2/q19.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000020'::uuid, 20, 'Question 20. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Coronary arteries supply the heart muscle itself, and a blockage restricts that supply.', '/questions/nst2-biology-2/q20.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000021'::uuid, 21, 'One of the symptoms of the disease cholera is diarrhoea. This is due to water loss by osmosis
caused by the cholera toxin.
What is the effect of cholera toxins that results in diarrhoea?', 'secretion of chloride ions out of the small intestine lowering the water potential', 'secretion of chloride ions out of the small intestine raising the water potential', 'secretion of chloride ions into the small intestine lowering the water potential', 'secretion of chloride ions into the small intestine raising the water potential', 'C', 'Chloride secretion lowers the water potential in the gut lumen, so water moves into it by osmosis.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000022'::uuid, 22, 'Which statement about immunity is correct?', 'A part of the antibody molecule has the same shape as the antigen it acts on.', 'Babies develop passive immunity from the antibodies they receive in breast milk.', 'Phagocytes produce antibodies.', 'Vaccines contain weakened antibodies.', 'B', 'Maternal antibodies supplied in breast milk provide passive immunity.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000023'::uuid, 23, 'Question 23. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'The diaphragm contracts during inhalation. Cilia move mucus towards the throat.', '/questions/nst2-biology-2/q23.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000024'::uuid, 24, 'Vigorous exercise can cause an oxygen debt.
Which process removes the oxygen debt?', 'aerobic respiration of lactic acid in the liver', 'a decrease in breathing rate', 'a decrease in heart rate', 'an increase in blood supply to the skin', 'A', 'After exercise, extra oxygen allows accumulated lactate to be broken down aerobically.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000025'::uuid, 25, 'In healthy people, which substance is completely reabsorbed into the blood from the kidney
nephrons?', 'glucose', 'salts', 'urea', 'water', 'A', 'A healthy kidney normally reabsorbs all the glucose filtered into its nephrons.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000026'::uuid, 26, 'Question 26. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'In bright light the pupil is small. Focusing on a nearby screen requires a thicker lens.', '/questions/nst2-biology-2/q26.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000027'::uuid, 27, 'What describes how the body maintains a constant internal temperature on a hot day?', 'Vasoconstriction increases blood flow to the skin surface capillaries.', 'Vasoconstriction decreases blood flow to the skin surface capillaries.', 'Vasodilation increases blood flow to the skin surface capillaries.', 'Vasodilation decreases blood flow to the skin surface capillaries.', 'C', 'Vasodilation increases blood flow near the skin surface, increasing heat loss.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000028'::uuid, 28, 'What would lead to a decrease in blood glucose concentration?', 'increased release of adrenaline', 'increased release of amylase', 'increased release of glucagon', 'increased release of insulin', 'D', 'Insulin lowers blood glucose by promoting glucose uptake and storage.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000029'::uuid, 29, 'Which statement about antibiotics is correct?', 'Antibiotics do not affect bacteria but kill viruses.', 'Antibiotics do not affect bacteria or viruses.', 'Antibiotics kill bacteria and kill viruses.', 'Antibiotics kill bacteria but do not affect viruses.', 'D', 'Antibiotics act on bacteria but do not treat viral infections.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000030'::uuid, 30, 'Question 30. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'X indicates the pollen tube growing towards an ovule.', '/questions/nst2-biology-2/q30.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000031'::uuid, 31, 'Question 31. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'The acrosome helps a sperm penetrate the egg’s outer layers. The flagellum and mitochondria support movement.', '/questions/nst2-biology-2/q31.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000032'::uuid, 32, 'Which word is used to describe stem cells?', 'gametes', 'haploid', 'homozygous', 'unspecialised', 'D', 'Stem cells are unspecialised and can differentiate into specialised cells.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000033'::uuid, 33, 'Question 33. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Progesterone rises after ovulation and falls before menstruation if pregnancy does not occur.', '/questions/nst2-biology-2/q33.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000034'::uuid, 34, 'Question 34. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'The diagnostic pattern is two affected parents having an unaffected child. A recessive disorder would affect all their children.', '/questions/nst2-biology-2/q34.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000035'::uuid, 35, 'Question 35. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Meiosis produces genetically varied cells. Tissue repair uses mitosis.', '/questions/nst2-biology-2/q35.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000036'::uuid, 36, 'Question 36. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Individuals resembling seaweed had a survival advantage and passed on alleles for their appearance.', '/questions/nst2-biology-2/q36.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000037'::uuid, 37, 'What is the main source of energy input to biological systems?', 'glucose', 'oxygen', 'plants', 'the Sun', 'D', 'Sunlight supplies the initial energy for most biological systems.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000038'::uuid, 38, 'Which organisms remove nitrate ions from soil?', 'denitrifying bacteria and nitrogen-fixing bacteria in root nodules', 'denitrifying bacteria and plants', 'nitrifying bacteria and plants', 'nitrogen-fixing bacteria in root nodules', 'B', 'Plants absorb nitrate ions, while denitrifying bacteria convert nitrate into nitrogen gas.', null),
    ('biology', 'a7260000-0000-4000-8000-000000000039'::uuid, 39, 'Question 39. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Habitat destruction and other pressures such as hunting reduce populations and can make species endangered.', '/questions/nst2-biology-2/q39.webp'),
    ('biology', 'a7260000-0000-4000-8000-000000000040'::uuid, 40, 'Question 40. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Changing crop DNA to improve nutritional quality is genetic modification. Selective breeding is a different process.', '/questions/nst2-biology-2/q40.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000001'::uuid, 1, 'A gas is heated. The pressure is kept constant.
Which statement describes the behaviour of the particles in the gas?', 'The particles move faster and become closer together.', 'The particles move faster and become further apart.', 'The particles move more slowly and become closer together.', 'The particles move more slowly and become further apart.', 'B', 'At constant pressure, the hotter gas expands. Its particles move faster and become farther apart.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000002'::uuid, 2, 'Question 2. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'The ice absorbs energy while melting, and the temperature stays constant while ice and water coexist.', '/questions/nst2-chemistry-2/q02.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000003'::uuid, 3, 'Question 3. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Sulfur dioxide is acidic and turns the indicator red. Its larger relative molecular mass means it diffuses more slowly.', '/questions/nst2-chemistry-2/q03.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000004'::uuid, 4, 'Question 4. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'The nucleus is positively charged, and most of the atom is empty space.', '/questions/nst2-chemistry-2/q04.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000005'::uuid, 5, 'Question 5. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'The number of occupied shells gives the period, and the outer electrons determine the group for these elements.', '/questions/nst2-chemistry-2/q05.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000006'::uuid, 6, 'Which statement explains why isotopes of the same element have the same chemical properties?', 'They have different numbers of protons in their nucleus.', 'They have different numbers of neutrons in their nucleus.', 'They have the same electronic configuration.', 'They have the same number of electrons as protons.', 'C', 'Isotopes have the same electron arrangement, so they have similar chemical properties.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000007'::uuid, 7, 'Question 7. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Potassium chloride has strong attractions between ions. It conducts only when the ions are free to move.', '/questions/nst2-chemistry-2/q07.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000008'::uuid, 8, 'Question 8. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Nitrogen has three shared pairs. Ethene has four C–H bonds and a C=C double bond, totalling six shared pairs.', '/questions/nst2-chemistry-2/q08.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000009'::uuid, 9, 'Question 9. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Nitrogen contributes seven electrons and three hydrogen atoms contribute one each, making ten.', '/questions/nst2-chemistry-2/q09.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000010'::uuid, 10, 'Question 10. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', '8.5 g of ammonia is 0.5 mol, giving 0.75 mol of copper theoretically. The percentage yield is 26.4/48.0 × 100 = 55.0%.', '/questions/nst2-chemistry-2/q10.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000011'::uuid, 11, 'Question 11. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Divide the subscripts in C₂H₄O₂ by two to get CH₂O.', '/questions/nst2-chemistry-2/q11.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000012'::uuid, 12, 'Question 12. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Two moles of MgCl₂ contain four moles of chloride ions. Multiply four by the Avogadro constant.', '/questions/nst2-chemistry-2/q12.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000013'::uuid, 13, 'Question 13. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'The object is the cathode, so copper ions gain electrons and deposit on its surface. The copper anode replenishes the ions.', '/questions/nst2-chemistry-2/q13.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000014'::uuid, 14, 'Which statement about electrolysis is correct?', 'Chemical energy is converted to electrical energy.', 'Electrons flow through the electrolyte.', 'Ionic compounds are broken down.', 'Metals are formed at the positive electrode.', 'C', 'Electrolysis uses electricity to decompose an ionic compound when its ions can move.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000015'::uuid, 15, 'Question 15. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'For the displayed equation, 2(436) + E(O=O) − 4(464) = −486, giving 498 kJ/mol.', '/questions/nst2-chemistry-2/q15.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000016'::uuid, 16, 'Question 16. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'The greatest energy release corresponds to the largest downward difference from reactants to products.', '/questions/nst2-chemistry-2/q16.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000017'::uuid, 17, 'When calcium carbonate is heated strongly, a gas is given off.
Which word describes this change?', 'chemical', 'exothermic', 'physical', 'reduction', 'A', 'Heating calcium carbonate creates new substances, so the change is chemical.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000018'::uuid, 18, 'Question 18. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Doubling acid concentration raises the rate, with the same final gas volume because the acid is in excess.', '/questions/nst2-chemistry-2/q18.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000019'::uuid, 19, 'Question 19. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Higher temperature increases kinetic energy and collision frequency. It does not change activation energy.', '/questions/nst2-chemistry-2/q19.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000020'::uuid, 20, 'Question 20. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Lower pressure favours the side with more gas molecules, and higher temperature favours the endothermic forward reaction.', '/questions/nst2-chemistry-2/q20.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000021'::uuid, 21, 'Question 21. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'The Contact process uses vanadium(V) oxide, a temperature around 450 °C and pressure close to atmospheric.', '/questions/nst2-chemistry-2/q21.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000022'::uuid, 22, 'Question 22. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Magnesium gains oxygen to become magnesium oxide, so magnesium is oxidised.', '/questions/nst2-chemistry-2/q22.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000023'::uuid, 23, 'Question 23. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Chlorine gains electrons to become chloride ions. Bromide loses electrons to become bromine.', '/questions/nst2-chemistry-2/q23.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000024'::uuid, 24, 'Which gas is produced when ammonium chloride is warmed with aqueous sodium hydroxide?', 'ammonia', 'chlorine', 'hydrogen', 'nitrogen', 'A', 'When ammonium ions are warmed with hydroxide ions, they release ammonia.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000025'::uuid, 25, 'Question 25. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Ethanoic acid partially ionises in water, giving a reversible equation and ethanoate ions.', '/questions/nst2-chemistry-2/q25.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000026'::uuid, 26, 'Question 26. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Aluminium oxide is amphoteric. Copper(II) oxide is basic and reacts with acid.', '/questions/nst2-chemistry-2/q26.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000027'::uuid, 27, 'Which statement about elements in Period 3 of the Periodic Table is correct?', 'Aluminium is a non-metal in Group III.', 'Argon is in Group VIII and has eight electrons in its outer electron shell.', 'Magnesium is in Group II and has three electrons in its outer electron shell.', 'Sulfur is a metal in Group VI.', 'B', 'Argon has a complete outer shell of eight electrons and is in Group VIII.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000028'::uuid, 28, 'Question 28. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Halogens occur as diatomic molecules and become less reactive down the group.', '/questions/nst2-chemistry-2/q28.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000029'::uuid, 29, 'Question 29. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'A high melting point, high density and coloured compound identify P as a likely transition element.', '/questions/nst2-chemistry-2/q29.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000030'::uuid, 30, 'Question 30. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Propanoic acid is weak and partially ionises. Its ester with ethanol is ethyl propanoate.', '/questions/nst2-chemistry-2/q30.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000031'::uuid, 31, 'Question 31. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Plastic blocks oxygen and water from reaching the metal. Iron loses electrons during oxidation.', '/questions/nst2-chemistry-2/q31.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000032'::uuid, 32, 'Question 32. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Iron displaces copper from solution, showing that iron is more easily oxidised than copper.', '/questions/nst2-chemistry-2/q32.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000033'::uuid, 33, 'Which pollutant leads to the deoxygenation of water in ponds and lakes?', 'fertilisers containing nitrates and phosphates', 'toxic metal compounds', 'combustion products of fossil fuels', 'acid rain', 'A', 'Excess nutrients can drive algal blooms. Decomposition uses dissolved oxygen.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000034'::uuid, 34, 'Which statement identifies a sample of water as pure?', 'It melts at room temperature.', 'It turns anhydrous copper(II) sulfate blue.', 'It turns hydrated cobalt(II) chloride from blue to pink.', 'It boils at 100°C.', 'D', 'A pure sample has a fixed boiling point, 100 °C at standard atmospheric pressure.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000035'::uuid, 35, 'Question 35. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Carbon monoxide reduces nitrogen oxides in the catalytic converter and is oxidised to carbon dioxide.', '/questions/nst2-chemistry-2/q35.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000036'::uuid, 36, 'What is a disadvantage of producing ethanol using the catalytic addition of steam to ethene?', 'the energy cost is low', 'the process is continuous', 'the process uses a non-renewable raw material', 'the ethanol is pure', 'C', 'Industrial hydration uses ethene, a feedstock generally obtained from a finite fossil resource.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000037'::uuid, 37, 'Which statement about the polymer PET is correct?', 'It can be broken down into its monomers and re-polymerised.', 'It is an addition polymer.', 'It is a polyamide.', 'It is made from amino acid monomers.', 'A', 'PET can be broken down into monomers and polymerised again.', null),
    ('chemistry', 'a7270000-0000-4000-8000-000000000038'::uuid, 38, 'Question 38. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Compounds 2, 3 and 5 all contain the alcohol functional group.', '/questions/nst2-chemistry-2/q38.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000039'::uuid, 39, 'Question 39. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Ultraviolet light initiates substitution, and hydrogen chloride forms as a product.', '/questions/nst2-chemistry-2/q39.webp'),
    ('chemistry', 'a7270000-0000-4000-8000-000000000040'::uuid, 40, 'Question 40. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'A locating agent makes separated colourless substances visible on a chromatogram.', '/questions/nst2-chemistry-2/q40.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000001'::uuid, 1, 'Question 1. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Mass and energy have magnitude only. Weight and acceleration also have direction.', '/questions/nst2-physics-2/q01.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000002'::uuid, 2, 'Which name is given to the quantity of matter in an object?', 'density', 'mass', 'volume', 'weight', 'B', 'Mass measures the quantity of matter in an object.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000003'::uuid, 3, 'Question 3. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Mass stays constant, while weight changes with gravitational field strength.', '/questions/nst2-physics-2/q03.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000004'::uuid, 4, 'Question 4. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Convert 2.5 kg to 2500 g and divide by 480 cm³ to get about 5.2 g/cm³.', '/questions/nst2-physics-2/q04.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000005'::uuid, 5, 'Question 5. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Equilibrium requires no resultant force and no resultant turning effect. The two forces must be equal, opposite and on the same line.', '/questions/nst2-physics-2/q05.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000006'::uuid, 6, 'Question 6. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Take upward as positive. The change is mv₂ − (−mv₁) = m(v₁ + v₂).', '/questions/nst2-physics-2/q06.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000007'::uuid, 7, 'Question 7. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Use v² = 2gh for a drop from rest: √(2 × 9.8 × 50) ≈ 31 m/s.', '/questions/nst2-physics-2/q07.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000008'::uuid, 8, 'Question 8. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Coal stores chemical energy, and the moving generator has kinetic energy.', '/questions/nst2-physics-2/q08.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000009'::uuid, 9, 'Question 9. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'The ice melts. Water vapour in the surrounding air condenses on the cold glass.', '/questions/nst2-physics-2/q09.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000010'::uuid, 10, 'Question 10. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Constant temperature keeps average kinetic energy unchanged. Halving volume doubles pressure.', '/questions/nst2-physics-2/q10.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000011'::uuid, 11, 'Question 11. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'At constant temperature, pressure is inversely proportional to volume, giving a falling curve.', '/questions/nst2-physics-2/q11.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000012'::uuid, 12, 'Question 12. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'The most energetic particles escape from the surface, reducing the average kinetic energy and temperature of the remaining liquid.', '/questions/nst2-physics-2/q12.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000013'::uuid, 13, 'Wet clothes are put out on a line to allow the water in the clothes to evaporate.
Which type of weather would cause the water to evaporate most quickly?', 'a cold day with no wind', 'a cold day with wind', 'a hot day with no wind', 'a hot day with wind', 'D', 'Warm and windy conditions increase evaporation from the clothes.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000015'::uuid, 15, 'A solar water heater is designed to absorb energy from sunlight.
Which surface texture and colour would be best for the solar water heater?', 'dull black', 'shiny black', 'dull white', 'shiny white', 'A', 'Dull black surfaces absorb thermal radiation efficiently.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000016'::uuid, 16, 'Which statement about waves is correct?', 'Waves do not transfer either energy or matter.', 'Waves transfer both energy and matter.', 'Waves transfer energy without transferring matter.', 'Waves transfer matter without transferring energy.', 'C', 'Waves transfer energy, while the particles of a medium oscillate without travelling with the wave.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000017'::uuid, 17, 'Question 17. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Incidence and reflection angles are equal. As each approaches 90°, the angle between the rays approaches 180°.', '/questions/nst2-physics-2/q17.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000018'::uuid, 18, 'Question 18. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'The light must be in the more optically dense medium and the incidence angle must exceed the critical angle.', '/questions/nst2-physics-2/q18.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000019'::uuid, 19, 'Question 19. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Using Snell’s law from air gives n = sin 40° / sin 30° ≈ 1.29.', '/questions/nst2-physics-2/q19.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000020'::uuid, 20, 'Question 20. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'A higher refractive index reduces the critical angle, making total internal reflection possible over a wider range of incident angles.', '/questions/nst2-physics-2/q20.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000021'::uuid, 21, 'Which region of the electromagnetic spectrum is used for detecting fake bank notes?', 'radio', 'microwaves', 'ultraviolet', 'X-rays', 'C', 'Ultraviolet light makes security features on some banknotes fluoresce.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000022'::uuid, 22, 'Question 22. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'A compression and the nearest rarefaction are half a wavelength apart. The wavelength is 0.050 m, so f = 330/0.050 = 6600 Hz.', '/questions/nst2-physics-2/q22.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000023'::uuid, 23, 'Which waves are used in the medical scanning of soft tissue?', 'gamma rays', 'infrared', 'microwaves', 'ultrasound', 'D', 'Ultrasound is used to image soft tissue.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000024'::uuid, 24, 'Question 24. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'Soft iron is suitable for temporary magnets; steel retains magnetisation for a permanent magnet.', '/questions/nst2-physics-2/q24.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000025'::uuid, 25, 'Question 25. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'The magnetic field is strongest where its field lines are closest together.', '/questions/nst2-physics-2/q25.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000026'::uuid, 26, 'Question 26. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Put the ammeter in series with R and the voltmeter across R.', '/questions/nst2-physics-2/q26.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000027'::uuid, 27, 'Question 27. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'A diode conducts in the forward direction and blocks current when reverse biased.', '/questions/nst2-physics-2/q27.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000028'::uuid, 28, 'When a conductor in a complete circuit cuts across a magnetic field, a current is induced in the
conductor.
Which statement about the induced current is correct?', 'The induced current is in the same direction as the motion of the conductor.', 'The induced current is in the opposite direction to the motion of the conductor.', 'The direction of the induced current is in the same direction as the magnetic field.', 'The direction of the induced current opposes the change causing it.', 'D', 'Induced e.m.f. depends on how rapidly magnetic flux changes, and reversing the cut direction reverses the current direction.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000029'::uuid, 29, 'Question 29. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Inside the solenoid, the field at X and Y is approximately uniform. The field outside at Z is weaker.', '/questions/nst2-physics-2/q29.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000030'::uuid, 30, 'Question 30. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Reversing either field or current reverses the force. Alternating current therefore leads to alternating force.', '/questions/nst2-physics-2/q30.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000031'::uuid, 31, 'Question 31. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'A transformer needs a changing magnetic flux, so both primary and secondary currents are alternating.', '/questions/nst2-physics-2/q31.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000032'::uuid, 32, 'Question 32. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'D', 'Most particles pass through. A small number scatter, sometimes through large angles, because the positive nucleus is small.', '/questions/nst2-physics-2/q32.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000033'::uuid, 33, 'Question 33. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'The nucleus has 79 protons, so its relative charge is +79.', '/questions/nst2-physics-2/q33.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000034'::uuid, 34, 'Question 34. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Hydrogen-2 has one proton and one neutron. Its nucleus has relative charge +1.', '/questions/nst2-physics-2/q34.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000035'::uuid, 35, 'Question 35. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'C', 'Paper makes essentially no difference. Aluminium stops beta radiation, and lead greatly reduces the remaining gamma radiation.', '/questions/nst2-physics-2/q35.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000036'::uuid, 36, 'The reading on a detector placed near a radioactive material is 536 counts per second.
The background count rate is 44 counts per second.
The half-life of the radioactive material is 34 hours.
What is the reading on the detector after 68 hours?', '44 counts per second', '123 counts per second', '134 counts per second', '167 counts per second', 'D', 'Subtract the background to obtain 492 counts/s. Two half-lives leave 123, then add back 44 to get 167 counts/s.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000037'::uuid, 37, 'Question 37. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'B', 'At closest approach, gravitational potential energy is lowest and the orbital speed is highest.', '/questions/nst2-physics-2/q37.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000038'::uuid, 38, 'What is the main process that powers the Sun?', 'burning of helium and oxygen', 'burning of hydrogen and oxygen', 'nuclear fusion of hydrogen to form helium', 'nuclear fission of helium to form hydrogen', 'C', 'Nuclear fusion combines hydrogen nuclei to form helium and releases energy.', null),
    ('physics', 'a7280000-0000-4000-8000-000000000039'::uuid, 39, 'Question 39. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Using Hubble’s law gives v = H₀d = 660 km/s with the value used in this exam.', '/questions/nst2-physics-2/q39.webp'),
    ('physics', 'a7280000-0000-4000-8000-000000000040'::uuid, 40, 'Question 40. Read the prompt and choices in the image, then choose A, B, C or D.', 'Option A', 'Option B', 'Option C', 'Option D', 'A', 'Supernova brightness can indicate distance. The shift in spectral wavelength indicates recession speed.', '/questions/nst2-physics-2/q40.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000001'::uuid, 1, 'Two adjacent sides of parallelogram ABCD are shown. What are the coordinates of D?', '(-3, 3)', '(-3, 7)', '(-11, 3)', '(3, 7)', 'B', 'Add the displacement from B to C, (4, 2), to A = (-7, 5).', '/questions/nst2-math-2/q01.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000002'::uuid, 2, 'A toy is chosen from a box. The probability it is wooden is 0.6. What is the probability it is not wooden?', '0.6', '0.04', '0.4', '1.6', 'C', 'Subtract the probability of picking wood from 1.', null),
    ('math', 'a7250000-0000-4000-8000-000000000003'::uuid, 3, 'A box contains wooden, plastic and metal toys. There are 14 plastic and 14 metal toys, and P(wooden) = 0.6. Find the number of wooden toys and the probabilities for plastic and metal, respectively.', '42, 0.2, 0.2', '28, 0.2, 0.2', '42, 0.4, 0.4', '70, 0.2, 0.2', 'A', 'The 28 non-wooden toys are 40% of the total, so there are 70 toys. Each other type has probability 14/70.', null),
    ('math', 'a7250000-0000-4000-8000-000000000004'::uuid, 4, 'Sequence A has nth term 60 − 4n and sequence B has nth term n² − 300. What are their fifth terms, respectively?', '56 and −299', '40 and −295', '44 and −284', '40 and −275', 'D', 'Substitute n = 5 into both expressions.', null),
    ('math', 'a7250000-0000-4000-8000-000000000005'::uuid, 5, 'A sequence has nth term n² − 300, where n is a positive integer. Find the smallest positive term.', '11', '17', '24', '61', 'C', '17² = 289 and 18² = 324, so the first positive term is 324 − 300 = 24.', null),
    ('math', 'a7250000-0000-4000-8000-000000000006'::uuid, 6, 'Find the greatest odd factor common to 140 and 210.', '7', '35', '21', '70', 'B', 'The greatest common factor is 70, whose greatest odd factor is 35.', null),
    ('math', 'a7250000-0000-4000-8000-000000000007'::uuid, 7, 'Calculate ∛343 − √40.96.', '0.6', '−0.6', '3.4', '13.4', 'A', 'The two roots are 7 and 6.4.', null),
    ('math', 'a7250000-0000-4000-8000-000000000008'::uuid, 8, 'Calculate (192 + 4 × 16) raised to the power 1.25.', '256', '320', '512', '1024', 'D', 'The bracket equals 256. Its fourth root is 4, and 4⁵ = 1024.', null),
    ('math', 'a7250000-0000-4000-8000-000000000009'::uuid, 9, 'Five congruent kites are arranged as shown. Angle DAB = 40° and DCE is straight. Find x.', '125°', '145°', '150°', '160°', 'B', 'The five equal angles and the sixth equal sector along DCE give a kite angle of 180°/6 = 30°. The two remaining equal angles are (360° − 40° − 30°)/2.', '/questions/nst2-math-2/q06.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000010'::uuid, 10, 'A right isosceles triangle has perpendicular sides JK and JL, both 12.8 cm. A semicircle with diameter JL is attached outside the triangle. Find the total area to three significant figures.', '82.0 cm²', '128 cm²', '146 cm²', '211 cm²', 'C', 'Add ½ × 12.8² and ½π × 6.4², giving about 146.26 cm².', null),
    ('math', 'a7250000-0000-4000-8000-000000000011'::uuid, 11, 'A right isosceles triangle has perpendicular sides JK and JL, both 12.8 cm. A semicircle with diameter JL is attached outside the triangle. Find the outer perimeter to three significant figures.', '51.0 cm', '38.2 cm', '43.7 cm', '63.8 cm', 'A', 'Add JK, the hypotenuse KL and the semicircular arc: 12.8 + 12.8√2 + 6.4π.', null),
    ('math', 'a7250000-0000-4000-8000-000000000012'::uuid, 12, 'Find the nth term of 11, 18, 25, 32, 39, …', '7n + 11', '4n + 7', '11n − 4', '7n + 4', 'D', 'The common difference is 7, and the first term is 11.', null),
    ('math', 'a7250000-0000-4000-8000-000000000013'::uuid, 13, 'A car worth $8000 loses 25% of its value each year. How much is it worth after three years?', '$2000', '$3375', '$4500', '$6000', 'B', 'Multiply by 0.75 for each year: 8000 × 0.75³ = 3375.', null),
    ('math', 'a7250000-0000-4000-8000-000000000014'::uuid, 14, 'An investment of $1500 grows to $1656.73 after eight years at a fixed annual compound rate. Find the annual rate to two decimal places.', '1.05%', '1.31%', '1.25%', '10.45%', 'C', 'The annual multiplier is (1656.73/1500) raised to the power 1/8, about 1.0125.', null),
    ('math', 'a7250000-0000-4000-8000-000000000015'::uuid, 15, 'Which inequalities define the unshaded region R?', 'y < x, x < 6, and 1 ≤ y ≤ 5', 'y ≤ x, x ≤ 6, and 1 < y < 5', 'y > x, x < 6, and 1 ≤ y ≤ 5', 'y < x, x > 6, and 1 ≤ y ≤ 5', 'A', 'R lies below y = x and left of x = 6. Dashed boundaries are excluded, while the solid horizontal boundaries are included.', '/questions/nst2-math-2/q11.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000016'::uuid, 16, 'Solve (3x/2) + 5y = 5 and 4x − 3y = 46.', 'x = 10, y = 2', 'x = −2, y = 10', 'x = 5, y = −1', 'x = 10, y = −2', 'D', 'Multiply the first equation by 2 to get 3x + 10y = 10. Eliminating x gives y = −2, then x = 10.', null),
    ('math', 'a7250000-0000-4000-8000-000000000017'::uuid, 17, 'Find p in the cyclic quadrilateral shown.', '58°', '62°', '80°', '100°', 'B', 'The opposite angles 5m and 4m sum to 180°, so m = 20. The angle opposite p is 118°.', '/questions/nst2-math-2/q13.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000018'::uuid, 18, 'A circle of radius 9 cm has a minor sector with central angle 48°. Find the area of the major sector to three significant figures.', '33.9 cm²', '254 cm²', '221 cm²', '196 cm²', 'C', 'The major angle is 312°. Its area is (312/360)π × 9².', '/questions/nst2-math-2/q14.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000019'::uuid, 19, 'Write the decimal 0.1464646… (with 46 repeating after the initial 1) as a fraction in simplest form.', '29/198', '146/999', '73/500', '46/99', 'A', 'If x is the decimal, subtract 10x from 1000x to obtain 990x = 145. Simplify 145/990.', null),
    ('math', 'a7250000-0000-4000-8000-000000000020'::uuid, 20, 'Which region represents M′ ∪ N′ for two overlapping sets M and N?', 'Only the intersection', 'Only the region outside both sets', 'Everything inside at least one set', 'Everything except the intersection of M and N', 'D', 'By De Morgan’s law, M′ ∪ N′ = (M ∩ N)′.', null),
    ('math', 'a7250000-0000-4000-8000-000000000021'::uuid, 21, 'Use the Venn diagram to find n(B ∩ (A′ ∪ C)).', '7', '17', '20', '33', 'B', 'In B, include regions 3, 4 and 10. The region with 16 is in A but outside C.', '/questions/nst2-math-2/q16.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000022'::uuid, 22, 'Two sides of a triangle are 6.7 cm and 5.9 cm, with an included angle of 81°. Find its area to three significant figures.', '3.09 cm²', '39.0 cm²', '19.5 cm²', '19.8 cm²', 'C', 'Use ½ab sin C = ½ × 6.7 × 5.9 × sin 81°.', '/questions/nst2-math-2/q17.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000023'::uuid, 23, 'The graph shows y = x³ + 4x² − 2. On the displayed interval, where does it intersect the line y = 2x, approximately?', 'x = −0.53 and x = 0.88', 'x = −0.88 and x = 0.53', 'x = −1 and x = 1', 'x = −1.5 and x = 0.5', 'A', 'Draw the line y = 2x through the origin and read the x-coordinates of the intersections.', '/questions/nst2-math-2/q18.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000024'::uuid, 24, 'Factorise 12m² − 75t² completely.', '3(2m + 5t)²', '3(4m − 25t)(m + t)', '(12m + 75t)(m − t)', '3(2m + 5t)(2m − 5t)', 'D', 'Factor out 3, then use the difference of two squares.', null),
    ('math', 'a7250000-0000-4000-8000-000000000025'::uuid, 25, 'Factorise xy + 15 + 3y + 5x completely.', '(x + 5)(y + 3)', '(x + 3)(y + 5)', '(x + 15)(y + 1)', '(x + 3)(y − 5)', 'B', 'Group x(y + 5) + 3(y + 5), then factor out y + 5.', null),
    ('math', 'a7250000-0000-4000-8000-000000000026'::uuid, 26, 'Solve 8 sin x + 6 = 1 for 0° ≤ x ≤ 360°. Give both solutions to one decimal place.', '38.7° and 141.3°', '141.3° and 218.7°', '218.7° and 321.3°', '210.0° and 330.0°', 'C', 'sin x = −5/8, so use the reference angle about 38.7° in quadrants III and IV.', null),
    ('math', 'a7250000-0000-4000-8000-000000000027'::uuid, 27, 'The cuboid has HD = 4 cm, EH = 6.5 cm and EF = 9.1 cm. Find the angle between CE and base CDHG to one decimal place.', '33.2°', '23.7°', '35.5°', '56.8°', 'A', 'The horizontal projection is CH = √(4² + 9.1²). The tangent of the angle is 6.5/CH.', '/questions/nst2-math-2/q21.webp'),
    ('math', 'a7250000-0000-4000-8000-000000000028'::uuid, 28, 'Stephan and Jen independently pick from separate bags containing only red and blue counters. P(Stephan picks red) = 0.4 and P(both pick red) = 0.25. Find P(both pick blue).', '0.150', '0.375', '0.600', '0.225', 'D', 'Jen’s red probability is 0.25/0.4 = 0.625, so the two blue probabilities multiply to 0.6 × 0.375.', null)
) as q(slug, id, position, prompt, a, b, c, d, answer, explanation, image_url)
cross join nst2_latihan2_set target
join public.practice_sections s on s.exam_set_id = target.id and s.slug = q.slug
on conflict (id) do nothing;

-- 20261121110000_seed_pradita_tes_tpa_latihan1.sql
-- Original academic and reasoning practice for SMA Pradita Dirgantara.
insert into public.exam_programs (code, name, description, sort_order)
values ('tes-pradita', 'Tryout SMA Pradita Dirgantara', 'Simulasi seleksi masuk SMA Pradita Dirgantara.', 3)
on conflict (code) do nothing;

insert into public.exam_types (program_id, code, name, description, sort_order)
select id, 'tes-tpa', 'TES TPA', 'Matematika, IPA, Bahasa Inggris, serta Psikotes & Logika.', 1
from public.exam_programs
where code = 'tes-pradita'
on conflict (program_id, code) do nothing;

insert into public.exam_sets (exam_type_id, set_number, code, title, description, sort_order)
select t.id, 1, 'latihan-1', 'TES TPA Latihan 1', 'Simulasi dengan soal orisinal dan pembahasan.', 1
from public.exam_types t
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-pradita' and t.code = 'tes-tpa'
on conflict (exam_type_id, set_number) do nothing;

create temporary table pradita_tpa_target on commit drop as
select e.id
from public.exam_sets e
join public.exam_types t on t.id = e.exam_type_id
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-pradita' and t.code = 'tes-tpa' and e.set_number = 1;

insert into public.practice_sections (
  exam_set_id, slug, title, description, order_index, recommended_minutes
)
select target.id, section.slug, section.title, section.description, section.position, section.minutes
from pradita_tpa_target target
cross join (values
  ('matematika', 'Matematika', 'Bilangan, aljabar, kuadrat, matriks, geometri, statistika, dan peluang.', 1, 25),
  ('ipa', 'IPA', 'Pengukuran, mekanika, gelombang, kalor, fluida, optik, kelistrikan, dan biologi.', 2, 25),
  ('bahasa-inggris', 'Bahasa Inggris', 'Reading, grammar, listening, dan latihan respons speaking.', 3, 25),
  ('psikotes-logika', 'Psikotes & Logika', 'Penalaran dan latihan respons dalam skenario kerja tim.', 4, 20)
) as section(slug, title, description, position, minutes)
on conflict (exam_set_id, slug) where exam_set_id is not null do nothing;

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, question_image_url, created_at
)
select q.id, s.id, q.prompt, q.a, q.b, q.c, q.d, '', q.answer, q.explanation,
       q.media, now() + q.position * interval '1 microsecond'
from (values
    ('matematika', 'a7290000-0000-4000-8000-000000000001'::uuid, 1, 'Ratusan sebuah bilangan adalah dua kali satuannya. Puluhannya dua lebih besar dari satuannya dan jumlah ketiga digitnya 14. Berapa bilangannya?', '635', '653', '563', '562', 'B', 'Jika satuannya x, maka 2x + x + 2 + x = 14, sehingga x = 3.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000002'::uuid, 2, 'Tiga tiket dewasa dan dua tiket anak berharga Rp88.000. Dua tiket dewasa dan tiga tiket anak berharga Rp82.000. Berapa harga empat tiket dewasa dan satu tiket anak?', 'Rp86.000', 'Rp92.000', 'Rp98.000', 'Rp94.000', 'D', 'Harga tiket dewasa Rp20.000 dan tiket anak Rp14.000. Substitusikan ke kombinasi yang ditanya.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000003'::uuid, 3, 'Saldo awal Rp40.000. Setoran minggu pertama Rp10.000 dan naik Rp5.000 setiap minggu. Kapan saldo pertama kali melebihi Rp150.000?', 'Minggu ke-6', 'Minggu ke-4', 'Minggu ke-5', 'Minggu ke-7', 'A', 'Saldo minggu ke-5 Rp140.000. Setoran minggu ke-6 Rp35.000, sehingga saldo menjadi Rp175.000.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000004'::uuid, 4, 'Luas taman dengan keliling 32 m adalah A(x) = x(16 − x). Pada x berapa luasnya maksimum?', '4 m', '12 m', '8 m', '16 m', 'C', 'A(x) = 64 − (x − 8)². Luas maksimal ketika suku kuadratnya nol.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000005'::uuid, 5, 'Akar positif x² − 9x + k = 0 berselisih 3. Berapa k?', '18', '12', '21', '27', 'A', 'Akar berjumlah 9 dan berselisih 3, jadi akarnya 3 dan 6. Hasil kalinya adalah k.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000006'::uuid, 6, 'The rows of [[2, 1], [1, 3]] give the quantities of notebooks and pens bought by teams A and B. The prices are Rp4,000 per notebook and Rp3,000 per pen. How much more does team B pay?', 'Rp1,000', 'Rp3,000', 'Rp4,000', 'Rp2,000', 'D', 'Multiply the rows by the price column. The totals are Rp11,000 and Rp13,000.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000007'::uuid, 7, 'Tangga 13 m bertumpu 5 m dari tembok. Kakinya digeser 7 m menjauhi tembok. Berapa jauh ujung atasnya turun?', '5 m', '6 m', '7 m', '12 m', 'C', 'Tinggi awal 12 m dan tinggi akhir 5 m menurut teorema Pythagoras.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000008'::uuid, 8, 'A map has a scale of 1:250. A garden occupies 48 cm² on the map. What is its actual area?', '120 m²', '300 m²', '192 m²', '3,000 m²', 'B', 'Each map centimetre represents 2.5 m, so 48 × 2.5² = 300 m².', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000009'::uuid, 9, 'Rata-rata delapan nilai adalah 76. Setelah satu nilai dihapus, rata-rata tujuh nilai menjadi 80. Berapa nilai yang dihapus?', '48', '44', '52', '60', 'A', 'Kurangkan jumlah yang baru dari jumlah awal: 8 × 76 − 7 × 80 = 48.', null),
    ('matematika', 'a7290000-0000-4000-8000-000000000010'::uuid, 10, 'A bag contains four red and three blue counters. Two are drawn without replacement. What is the probability of drawing different colours?', '2/7', '3/7', '4/7', '5/7', 'C', 'Add the probabilities of red then blue and blue then red: (4/7)(3/6) + (3/7)(4/6).', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000011'::uuid, 1, 'Gelas ukur berisi 45 mL air. Batu bermassa 66 g yang dicelupkan seluruhnya membuat skala menunjukkan 67 mL. Berapa massa jenis batu?', '3,0 g/cm³', '1,5 g/cm³', '2,2 g/cm³', '4,5 g/cm³', 'A', 'Volume batu 22 cm³, sehingga massa jenisnya 66/22.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000012'::uuid, 2, 'Sepeda menempuh 180 m dalam 30 detik, berhenti 20 detik, lalu menempuh 120 m dalam 10 detik. Berapa kelajuan rata-ratanya?', '6 m/s', '7,5 m/s', '5 m/s', '9 m/s', 'C', 'Bagi jarak total 300 m dengan waktu total 60 detik, termasuk waktu berhenti.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000013'::uuid, 3, 'A 2 kg trolley is pushed with 10 N against 4 N of friction. What is its acceleration?', '3 m/s²', '2 m/s²', '5 m/s²', '7 m/s²', 'A', 'The net force is 6 N. Divide by the mass to get 3 m/s².', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000014'::uuid, 4, 'Delapan siklus gelombang melewati satu titik dalam 2 detik. Jika cepat rambatnya 6 m/s, berapa panjang gelombangnya?', '0,75 m', '3 m', '12 m', '1,5 m', 'D', 'Frekuensi 4 Hz. Panjang gelombang adalah cepat rambat dibagi frekuensi.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000015'::uuid, 5, 'Campurkan 200 g air bersuhu 80 °C dengan 300 g air bersuhu 30 °C tanpa kalor keluar. Berapa suhu akhirnya?', '45 °C', '55 °C', '50 °C', '60 °C', 'C', 'Gunakan rata-rata berbobot massa: (200 × 80 + 300 × 30)/500.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000016'::uuid, 6, 'Two identical blocks are completely submerged at different depths in the same liquid. How do the deeper block’s top pressure and buoyant force compare with those of the other block?', 'Higher top pressure, greater buoyant force', 'Higher top pressure, equal buoyant force', 'Equal top pressure, greater buoyant force', 'Equal top pressure, equal buoyant force', 'B', 'Pressure rises with depth. The identical blocks displace equal volumes of the same liquid.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000017'::uuid, 7, 'Benda berada 30 cm di depan lensa cembung dengan fokus 10 cm. Di mana bayangan terbentuk?', '15 cm di sisi seberang lensa', '7,5 cm di sisi benda', '20 cm di sisi seberang lensa', '30 cm di sisi benda', 'A', 'Persamaan lensa memberi 1/s′ = 1/10 − 1/30 = 1/15.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000018'::uuid, 8, 'Two 6 Ω resistors are connected to a 12 V battery, first in series and then in parallel. How many times greater is the total current in parallel?', '2 times', '3 times', '4 times', '6 times', 'C', 'The series resistance is 12 Ω and the parallel resistance is 3 Ω. At constant voltage, current is inversely proportional to resistance.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000019'::uuid, 9, 'Permukaan bawah daun tanaman A diolesi vaselin. Tanaman B yang identik tidak diolesi. Sebagian besar stomata berada di bawah daun. Tanaman mana kehilangan lebih sedikit air?', 'B, karena permukaan daun terbuka.', 'A, karena banyak stomata tertutup.', 'A, karena akar berhenti menyerap air.', 'Keduanya sama, karena mendapat cahaya yang sama.', 'B', 'Vaselin menutup banyak jalur keluarnya uap air dan mengurangi transpirasi.', null),
    ('ipa', 'a7290000-0000-4000-8000-000000000020'::uuid, 10, 'Saat siku ditekuk untuk mengangkat buku, apa yang terjadi pada otot antagonis lengan atas?', 'Bisep mengendur dan trisep berkontraksi.', 'Keduanya mengendur.', 'Kedua otot mendorong lengan bawah.', 'Bisep berkontraksi dan trisep relatif mengendur.', 'D', 'Bisep menarik lengan bawah sehingga siku menekuk, sedangkan trisep adalah otot pelurusnya.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000021'::uuid, 1, 'Read the report.

Hana expected the computer room to use the most electricity. The dining hall used more, even after lunch. Her team found that several water heaters stayed on until evening. They installed timers and repeated the audit a week later.

Why did the team repeat the audit?', 'To check whether the timers reduced electricity use.', 'To find out when lunch started.', 'To show that the computer room had no meter.', 'To replace the water heaters.', 'A', 'Repeating the measurement lets the team compare use before and after installing timers.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000022'::uuid, 2, 'Read the report.

Hana expected the computer room to use the most electricity. The dining hall used more, even after lunch. Her team found that several water heaters stayed on until evening. They installed timers and repeated the audit a week later.

Which finding first challenged Hana’s expectation?', 'The meters stopped working.', 'The computer room closed for repairs.', 'The team held the audit after school.', 'The dining hall used more electricity.', 'D', 'The measured results contradict Hana’s original prediction about the computer room.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000023'::uuid, 3, 'Read the procedure.

Start with three identical cups and the same amount of water. Place them in sunlight, in shade and indoors. Measure the remaining water at the same time each day.

Why use the same amount of water at the start?', 'To guarantee all the water disappears at once.', 'To avoid having to measure the water.', 'To control one variable and compare the locations fairly.', 'To stop the temperature changing.', 'C', 'Starting volume is controlled so differences can be compared across locations.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000024'::uuid, 4, 'Read the announcement.

The exhibition opens at 10 a.m. Teams bringing electrical equipment must arrive by 8:45 a.m. for a safety check. Posters can be put up from 9:15 a.m. Visitors should enter through the east gate.

When must a team with a battery-powered model arrive?', 'At 9:15 a.m.', 'By 8:45 a.m.', 'At 10 a.m.', 'Any time before noon.', 'B', 'The model counts as electrical equipment, so the earlier deadline applies.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000025'::uuid, 5, 'By the time the judges arrived, our team ___ the model. Choose the best completion.', 'had tested', 'has tested', 'will test', 'is testing', 'A', 'The test happened before another event in the past, so use the past perfect.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000026'::uuid, 6, 'If we reduce the angle of the ramp, the trolley ___ more slowly. Choose the best completion.', 'had accelerated', 'would have accelerated', 'will accelerate', 'has accelerated', 'C', 'The first conditional uses the present simple in the if-clause and will plus a base verb for the result.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000027'::uuid, 7, 'Listen to the announcement. Under what condition will the group work in the lab instead?', 'If the library opens late.', 'If it is still raining at 8:00.', 'If the survey moves back to Friday.', 'If someone forgets the samples.', 'B', 'The speaker says they will work in the lab if the rain continues until eight.', '/questions/pradita-tpa-1/listening-1.wav'),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000028'::uuid, 8, 'Listen to the conversation. What should the main slides cover?', 'Every number in the table.', 'The complete set of data with no explanation.', 'Twelve different patterns.', 'Two patterns and one limitation.', 'D', 'The speaker puts the full table on the last slide and keeps the main slides for the interpretation.', '/questions/pradita-tpa-1/listening-2.wav'),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000029'::uuid, 9, 'Speaking practice. Say your answer aloud for 30–45 seconds: “Describe a time your first plan did not work. What did you change, and what happened?” Then choose the response that answers all parts.', '“Our model tipped over. I widened the base and tested it again. It stayed upright.”', '“I enjoy designing models.”', '“Our teacher let us work in teams.”', '“There are many ways to improve a plan.”', 'A', 'A complete answer explains the difficulty, the change and the result. Check your own spoken answer against those points.', null),
    ('bahasa-inggris', 'a7290000-0000-4000-8000-000000000030'::uuid, 10, 'Speaking practice. Say your answer aloud for 30–45 seconds: “Your team has one tablet and two urgent tasks. How would you decide who uses it first?” Then choose the clearest response.', '“I’d use it first because I asked.”', '“Technology is useful in school.”', '“I’d compare the deadlines, give the earlier task priority and agree on a handover time.”', '“Both people should finish somehow.”', 'C', 'An effective response gives a fair decision rule and a practical way to share the tablet.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000031'::uuid, 1, 'Tentukan suku berikutnya: 3, 7, 15, 31, 63, …', '95', '125', '127', '129', 'C', 'Setiap suku adalah dua kali suku sebelumnya ditambah satu.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000032'::uuid, 2, 'Semua anggota tim robotik ikut pengarahan. Sebagian peserta pengarahan membawa laptop. Apa yang pasti benar?', 'Semua anggota tim robotik membawa laptop.', 'Semua anggota tim robotik ikut pengarahan.', 'Tidak ada anggota tim robotik yang membawa laptop.', 'Semua peserta pengarahan adalah anggota tim robotik.', 'B', 'Informasi soal hanya memastikan bahwa setiap anggota tim ikut pengarahan.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000033'::uuid, 3, 'Jika alarm berfungsi, indikator menyala. Aturan ini selalu berlaku. Indikator tidak menyala. Apa kesimpulan yang sah?', 'Alarm tidak berfungsi.', 'Alarm berfungsi.', 'Lampu pasti rusak.', 'Alarm hanya berfungsi pada siang hari.', 'A', 'Modus tollens: jika P menyebabkan Q, dan Q tidak terjadi, maka P tidak terjadi.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000034'::uuid, 4, 'Eka tampil tepat setelah Dina. Gina tampil sebelum Dina. Fajar tidak tampil pertama. Urutan mana yang mungkin?', 'Dina, Eka, Gina, Fajar', 'Gina, Eka, Dina, Fajar', 'Gina, Dina, Eka, Fajar', 'Fajar, Gina, Dina, Eka', 'C', 'Gina mendahului pasangan berurutan Dina–Eka dan Fajar tidak boleh pertama.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000035'::uuid, 5, 'Pernyataan “Tidak semua peserta menyerahkan laporan” setara dengan apa?', 'Tidak ada peserta yang menyerahkan laporan.', 'Setidaknya satu peserta tidak menyerahkan laporan.', 'Setidaknya satu peserta menyerahkan laporan.', 'Tepat satu peserta menyerahkan laporan.', 'B', 'Menyangkal kata semua berarti terdapat satu pengecualian atau lebih.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000036'::uuid, 6, 'Huruf pada posisi ganjil digeser maju 1 langkah dan pada posisi genap 2 langkah. Bagaimana kata BUKU dikodekan?', 'CVLV', 'DWMV', 'CXMX', 'CWLW', 'D', 'B menjadi C, U menjadi W, K menjadi L, dan U menjadi W.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000037'::uuid, 7, 'Dengan waktu tersisa 12 menit, kamu buntu pada satu soal dan tiga soal lain belum dibaca. Kamu boleh kembali ke soal sebelumnya. Apa langkah paling efektif?', 'Tandai soal, kerjakan soal lain, lalu kembali jika masih ada waktu.', 'Habiskan seluruh waktu pada soal yang sama.', 'Akhiri ujian sekarang.', 'Jawab semua soal tersisa secara acak tanpa membaca.', 'A', 'Membagi waktu memberi peluang mengerjakan soal lain dan tetap memungkinkan pengecekan ulang.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000038'::uuid, 8, 'Tim menemukan angka keliru pada slide tepat sebelum presentasi. Apa langkah paling bertanggung jawab?', 'Biarkan angka keliru agar slide terlihat rapi.', 'Ganti dengan angka yang terlihat wajar.', 'Periksa sumber bersama tim, lalu koreksi atau jelaskan keterbatasannya.', 'Salahkan penyusun sebelum memeriksa sumber.', 'C', 'Verifikasi dan koreksi membantu menjaga akurasi tanpa mengalihkan waktu untuk menyalahkan anggota tim.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000039'::uuid, 9, 'Dua anggota tim berselisih tentang pembagian tugas. Apa langkah awal paling konstruktif bagi koordinator?', 'Dengarkan alasan keduanya, sepakati kriteria, lalu bagi tugas dengan jelas.', 'Pilih pihak yang paling dekat denganmu.', 'Biarkan sampai tenggat.', 'Ambil semua tugas tanpa berdiskusi.', 'A', 'Mendengar kendala kedua pihak memberi dasar pembagian yang adil dan bisa dijalankan.', null),
    ('psikotes-logika', 'a7290000-0000-4000-8000-000000000040'::uuid, 10, 'Setelah mendapat kritik tentang presentasi, respons mana paling membantu perbaikan berikutnya?', 'Hindari umpan balik berikutnya.', 'Terima seluruh saran tanpa menilai konteks.', 'Balas mengkritik pemberi masukan.', 'Minta contoh spesifik dan pilih satu perubahan yang bisa diuji.', 'D', 'Contoh konkret membantu menemukan masalah dan perubahan yang dapat dievaluasi.', null)
) as q(slug, id, position, prompt, a, b, c, d, answer, explanation, media)
cross join pradita_tpa_target target
join public.practice_sections s on s.exam_set_id = target.id and s.slug = q.slug
on conflict (id) do nothing;

-- 20261121120000_expand_pradita_tes_tpa.sql
-- Expand Pradita TES TPA Latihan 1 and add Latihan 2.
create temporary table pradita_type on commit drop as
select t.id
from public.exam_types t
join public.exam_programs p on p.id = t.program_id
where p.code = 'tes-pradita' and t.code = 'tes-tpa';

do $$
begin
  if not exists (
    select 1 from public.exam_sets e join pradita_type t on t.id = e.exam_type_id
    where e.set_number = 1
  ) then
    raise exception 'Jalankan migrasi Pradita TES TPA Latihan 1 terlebih dahulu.';
  end if;
end;
$$;

insert into public.exam_sets (exam_type_id, set_number, code, title, description, sort_order)
select id, 2, 'latihan-2', 'TES TPA Latihan 2', 'Simulasi kedua dengan soal orisinal dan pembahasan.', 2
from pradita_type
on conflict (exam_type_id, set_number) do nothing;

insert into public.practice_sections (
  exam_set_id, slug, title, description, order_index, recommended_minutes
)
select second.id, s.slug, s.title, s.description, s.order_index, s.recommended_minutes
from pradita_type t
join public.exam_sets first on first.exam_type_id = t.id and first.set_number = 1
join public.exam_sets second on second.exam_type_id = t.id and second.set_number = 2
join public.practice_sections s on s.exam_set_id = first.id
where s.slug in ('matematika', 'ipa', 'bahasa-inggris', 'psikotes-logika')
on conflict (exam_set_id, slug) where exam_set_id is not null do nothing;

insert into public.questions (
  id, section_id, question_text, option_a, option_b, option_c, option_d, option_e,
  correct_option, explanation, question_image_url, created_at
)
select q.id, s.id, q.prompt, q.a, q.b, q.c, q.d, '', q.answer, q.explanation,
       q.media, now() + q.position * interval '1 microsecond'
from (values
    (1, 'matematika', 'a7300000-0000-4000-8000-000000000001'::uuid, 11, 'Sisa pembagian 7³ oleh 5?', '3', '1', '2', '4', 'A', '343 = 5 × 68 + 3.', null),
    (1, 'matematika', 'a7300000-0000-4000-8000-000000000002'::uuid, 12, 'Jika f(x)=2x²−3, berapa f(−2)−f(1)?', '2', '4', '8', '6', 'D', 'f(−2)=5 dan f(1)=−1.', null),
    (1, 'matematika', 'a7300000-0000-4000-8000-000000000003'::uuid, 13, 'Dua dadu dilempar. Peluang jumlahnya 9?', '1/6', '1/12', '1/9', '1/18', 'C', 'Ada 4 pasangan dari 36 hasil sama mungkin.', null),
    (1, 'matematika', 'a7300000-0000-4000-8000-000000000004'::uuid, 14, 'Sebuah lingkaran berdiameter 14 cm. Luas seperempat lingkaran dengan π=22/7?', '77 cm²', '38,5 cm²', '154 cm²', '19,25 cm²', 'B', 'Luas penuh 154 cm², lalu bagi empat.', null),
    (1, 'matematika', 'a7300000-0000-4000-8000-000000000005'::uuid, 15, 'Median 4, 7, x, 12, 14 adalah 9. Berapa rata-ratanya?', '9,2', '9', '9,4', '10', 'A', 'x=9. Jumlah data 46, dibagi 5.', null),
    (1, 'ipa', 'a7300000-0000-4000-8000-000000000006'::uuid, 11, 'Benda didorong 30 N sejauh 4 m searah gaya. Berapa usahanya?', '7,5 J', '120 J', '26 J', '34 J', 'B', 'W=Fs=30×4.', null),
    (1, 'ipa', 'a7300000-0000-4000-8000-000000000007'::uuid, 12, 'Berapa tekanan hidrostatis pada kedalaman 2 m di air dengan ρ=1000 kg/m³ dan g=10 m/s²?', '20.000 Pa', '2.000 Pa', '10.000 Pa', '200.000 Pa', 'A', 'Tekanan hidrostatis ρgh.', null),
    (1, 'ipa', 'a7300000-0000-4000-8000-000000000008'::uuid, 13, 'Dua lampu identik dipasang paralel. Satu putus. Apa yang terjadi pada lampu lain jika sumber tegangannya ideal?', 'Padam.', 'Lebih redup.', 'Lebih terang.', 'Tetap menyala dengan terang yang sama.', 'D', 'Cabang lain tetap menerima tegangan yang sama.', null),
    (1, 'ipa', 'a7300000-0000-4000-8000-000000000009'::uuid, 14, 'Apa yang langsung berubah pada laju fotosintesis jika cahaya berkurang dan cahaya adalah faktor pembatas?', 'Laju meningkat.', 'Laju tetap.', 'Laju menurun.', 'Laju selalu menjadi nol.', 'C', 'Faktor pembatas yang berkurang menurunkan laju.', null),
    (1, 'ipa', 'a7300000-0000-4000-8000-000000000010'::uuid, 15, 'Apa fungsi utama ligamen pada sendi?', 'Menghubungkan otot dengan tulang.', 'Menghubungkan tulang dengan tulang.', 'Menghasilkan sel darah.', 'Mengirim impuls saraf.', 'B', 'Ligamen menstabilkan sendi. Tendon menghubungkan otot dengan tulang.', null),
    (1, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000011'::uuid, 11, 'The bus was delayed, yet all teams arrived before registration closed. What does “yet” signal?', 'Cause', 'Sequence', 'Contrast', 'An example', 'C', 'The outcome contrasts with what a delay might lead you to expect.', null),
    (1, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000012'::uuid, 12, 'Choose the completion: Neither of the two solutions ___ suitable.', 'are', 'is', 'were', 'have been', 'B', 'In formal usage, neither is singular here.', null),
    (1, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000013'::uuid, 13, 'Read: “Submit the form only after your mentor signs it.” What must happen first?', 'The mentor signs the form.', 'The form is submitted.', 'The mentor submits the form.', 'The form is printed twice.', 'A', 'Only after marks signing as a prerequisite.', null),
    (1, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000014'::uuid, 14, 'Listen to the announcement. Where should club members meet?', 'At the stream.', 'At the main gate.', 'At the lab entrance.', 'At the library.', 'D', 'The library is the meeting point.', '/questions/pradita-tpa-1/listening-1.wav'),
    (1, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000015'::uuid, 15, 'Speaking practice: Explain aloud how you would welcome a new teammate. Which response gives a concrete action and a reason?', '“New people are interesting.”', '“I’d wait for them to introduce themselves.”', '“I’d introduce them to everyone and pair them with a buddy so they know whom to ask.”', '“There are lots of teams.”', 'C', 'The response names actions and explains how they help.', null),
    (1, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000016'::uuid, 11, 'Tentukan angka berikutnya: 2, 6, 12, 20, 30, …', '36', '40', '44', '42', 'D', 'Selisihnya 4, 6, 8, 10, lalu 12.', null),
    (1, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000017'::uuid, 12, 'Jika P lebih tinggi dari Q dan Q lebih tinggi dari R, apa yang pasti benar?', 'R lebih tinggi dari P.', 'P setinggi R.', 'P lebih tinggi dari R.', 'R lebih tinggi dari Q.', 'C', 'Perbandingan tinggi bersifat transitif.', null),
    (1, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000018'::uuid, 13, 'Tes A harus sebelum B dan C harus setelah B. Urutan mana yang sah?', 'B, A, C', 'A, B, C', 'C, A, B', 'A, C, B', 'B', 'A mendahului B, lalu C mengikuti B.', null),
    (1, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000019'::uuid, 14, 'Anggota tim belum memahami instruksi. Apa langkah awal yang efektif?', 'Minta mereka menjelaskan pemahamannya, lalu klarifikasi poin yang keliru.', 'Langsung ganti semua anggota.', 'Lewati instruksi.', 'Ulangi instruksi lebih keras tanpa bertanya.', 'A', 'Mengecek pemahaman membantu menemukan bagian yang perlu diperjelas.', null),
    (1, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000020'::uuid, 15, 'Dua sumber data memberi hasil berbeda. Apa langkah awal yang baik?', 'Pilih angka yang lebih besar.', 'Ambil rata-rata tanpa memeriksa.', 'Abaikan keduanya.', 'Bandingkan metode dan satuan kedua sumber.', 'D', 'Perbedaan metode atau satuan dapat menjelaskan selisih hasil.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000021'::uuid, 1, 'Harga naik 20% lalu turun 20%. Jika awal Rp250.000, berapa harga akhirnya?', 'Rp240.000', 'Rp250.000', 'Rp230.000', 'Rp260.000', 'A', '250.000×1,2×0,8=240.000.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000022'::uuid, 2, 'Dua bilangan berbanding 3:5. Jika jumlahnya 64, berapa selisihnya?', '8', '24', '40', '16', 'D', 'Satu bagian bernilai 8, dan selisihnya dua bagian.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000023'::uuid, 3, 'Find the smallest positive integer divisible by 12 and 18.', '24', '54', '36', '72', 'C', 'The least common multiple is 2²×3².', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000024'::uuid, 4, 'Sebuah deret aritmetika memiliki suku ke-3 sebesar 11 dan suku ke-7 sebesar 27. Berapa suku pertama?', '1', '3', '4', '7', 'B', 'Bedanya (27−11)/4=4, jadi a₁=11−8.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000025'::uuid, 5, 'Jika 2(x−3)>x+5, nilai bulat positif terkecil yang memenuhi?', '12', '10', '11', '13', 'A', 'Pertidaksamaan menyederhana menjadi x>11.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000026'::uuid, 6, 'A line passes through (2,5) and (6,13). What is its y-intercept?', '−1', '2', '3', '1', 'D', 'The slope is 2, so 5=2(2)+b gives b=1.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000027'::uuid, 7, 'Sumbu simetri y=x²−8x+10 adalah?', 'x=−4', 'x=8', 'x=4', 'x=−8', 'C', 'Gunakan x=−b/(2a).', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000028'::uuid, 8, 'Jika akar x²−5x−14=0 adalah p dan q, berapa p²+q²?', '25', '53', '39', '81', 'B', 'p²+q²=(p+q)²−2pq=25+28.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000029'::uuid, 9, 'What is the determinant of [[4, 3], [2, 5]]?', '14', '10', '18', '26', 'A', 'Compute 4×5−3×2.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000030'::uuid, 10, 'Matriks [[2,0],[0,3]] mengalikan vektor kolom (4,−2). Apa hasilnya?', '(8,−2)', '(12,−4)', '(6,1)', '(8,−6)', 'D', 'Kalikan baris dengan kolom: 2×4 dan 3×(−2).', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000031'::uuid, 11, 'Bayangan tiang 6 m ketika bayangan tongkat 1,5 m adalah 2 m. Berapa tinggi tiang jika sudut datang cahaya sama?', '3 m', '6 m', '4,5 m', '8 m', 'C', 'Segitiga sebangun memberi tinggi/6=1,5/2.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000032'::uuid, 12, 'Sebuah tabung berjari-jari 3 cm dan tinggi 8 cm. Berapa volumenya?', '24π cm³', '72π cm³', '48π cm³', '144π cm³', 'B', 'V=πr²h=π×9×8.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000033'::uuid, 13, 'A group of 12 averages 70. Another group of 8 averages 85. What is the combined mean?', '76', '75', '77.5', '79', 'A', 'The total is 12×70+8×85=1520 across 20 scores.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000034'::uuid, 14, 'Data 2, 4, 5, 5, 7 ditambah satu nilai 13. Berapa median baru?', '4,5', '6', '7', '5', 'D', 'Nilai tengah ke-3 dan ke-4 keduanya 5.', null),
    (2, 'matematika', 'a7300000-0000-4000-8000-000000000035'::uuid, 15, 'Satu kartu diambil dari kartu bernomor 1 sampai 20. Peluang kelipatan 3 atau 5?', '1/2', '7/20', '9/20', '11/20', 'C', 'Ada 6 kelipatan 3 dan 4 kelipatan 5, dengan satu irisan, yaitu 15.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000036'::uuid, 1, 'Penggaris berskala mm menunjukkan ujung benda di 2,3 cm dan 8,7 cm. Berapa panjang benda?', '6,0 cm', '6,4 cm', '6,6 cm', '11,0 cm', 'B', 'Kurangkan kedua bacaan, bukan membaca ujung akhir saja.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000037'::uuid, 2, 'Mobil berubah kelajuan dari 6 m/s menjadi 18 m/s dalam 4 s secara teratur. Berapa percepatannya?', '3 m/s²', '2 m/s²', '4,5 m/s²', '6 m/s²', 'A', 'Perubahan kelajuan 12 m/s dibagi 4 s.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000038'::uuid, 3, 'A 3 kg object moves at 4 m/s. What is its kinetic energy?', '12 J', '36 J', '48 J', '24 J', 'D', 'Use E=½mv².', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000039'::uuid, 4, 'Mesin melakukan usaha 900 J dalam 15 s. Berapa dayanya?', '45 W', '90 W', '60 W', '135 W', 'C', 'Daya adalah usaha dibagi waktu.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000040'::uuid, 5, 'Gelombang berfrekuensi 5 Hz dan panjang 0,8 m. Seberapa jauh gelombang merambat dalam 3 s?', '4 m', '12 m', '8 m', '15 m', 'B', 'Kelajuan 5×0,8=4 m/s. Jaraknya 4×3.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000041'::uuid, 6, 'A pendulum completes 24 oscillations in 36 s. What is its period?', '1.5 s', '0.67 s', '12 s', '24 s', 'A', 'Divide elapsed time by the number of oscillations.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000042'::uuid, 7, 'Air 0,5 kg dipanaskan 10 °C. Jika kalor jenis air 4200 J/(kg·°C), berapa kalor yang diterima?', '2.100 J', '42.000 J', '84.000 J', '21.000 J', 'D', 'Q=mcΔT=0,5×4200×10.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000043'::uuid, 8, 'Mengapa sendok logam terasa lebih dingin daripada kayu pada suhu ruangan yang sama?', 'Logam selalu bersuhu lebih rendah.', 'Kayu menyerap lebih banyak kalor dari tangan.', 'Logam menghantarkan kalor dari tangan lebih cepat.', 'Kayu menghasilkan kalor sendiri.', 'C', 'Laju perpindahan kalor berbeda walau suhu awal sama.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000044'::uuid, 9, 'A hydraulic lift has input area 10 cm² and output area 50 cm². What output force results from 40 N of input force?', '8 N', '200 N', '40 N', '400 N', 'B', 'Equal pressure means the force scales with area, giving 5×40.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000045'::uuid, 10, 'Berkas cahaya masuk dari udara ke kaca dengan sudut datang bukan nol. Ke mana berkas dibiaskan?', 'Mendekati garis normal.', 'Menjauhi garis normal.', 'Selalu sejajar permukaan.', 'Selalu kembali ke udara.', 'A', 'Cahaya melambat saat memasuki kaca dan membelok mendekati normal.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000046'::uuid, 11, 'Sebuah resistor 4 Ω dan 8 Ω disusun seri pada sumber 12 V. Berapa tegangan pada resistor 8 Ω?', '2 V', '4 V', '12 V', '8 V', 'D', 'Arus seri 12/(4+8)=1 A. Tegangan pada 8 Ω adalah 8 V.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000047'::uuid, 12, 'Apa yang terjadi jika populasi ular pemangsa tikus turun, sementara faktor lain mula-mula tetap?', 'Populasi tikus langsung lenyap.', 'Populasi tikus pasti tetap.', 'Populasi tikus cenderung naik.', 'Populasi tikus berubah menjadi pemangsa ular.', 'C', 'Tekanan predasi berkurang sehingga lebih banyak tikus dapat bertahan.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000048'::uuid, 13, 'Bagian sel tumbuhan yang menangkap energi cahaya untuk fotosintesis?', 'Nukleus', 'Kloroplas', 'Vakuola', 'Dinding sel', 'B', 'Kloroplas mengandung pigmen seperti klorofil.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000049'::uuid, 14, 'Pada lengan bawah, siku menjadi titik tumpu, bisep menarik di antara siku dan beban tangan. Termasuk pengungkit jenis apa?', 'Jenis ketiga', 'Jenis pertama', 'Jenis kedua', 'Tidak termasuk pengungkit', 'A', 'Pada pengungkit jenis ketiga, kuasa terletak di antara titik tumpu dan beban.', null),
    (2, 'ipa', 'a7300000-0000-4000-8000-000000000050'::uuid, 15, 'Apa peran tendon Achilles saat berjinjit?', 'Mendorong otot betis dari tulang.', 'Menghubungkan tulang tumit dengan tulang jari.', 'Mengirim sinyal dari otak ke kaki.', 'Meneruskan tarikan otot betis ke tulang tumit.', 'D', 'Tendon menghubungkan otot dengan tulang dan meneruskan gaya tarikan.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000051'::uuid, 1, 'Read: “A garden team watered two identical plots equally. One plot was covered with dry leaves. After a week, its soil was moister.” What is the most reasonable inference?', 'The covered plot received more water.', 'The cover created extra soil.', 'The leaf cover reduced water loss.', 'The uncovered plot had no plants.', 'C', 'Equal watering makes reduced loss a reasonable explanation for the moisture difference.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000052'::uuid, 2, 'Read: “The bus was full, so Nia took the next one. She messaged her team to start without her.” Why did she send the message?', 'She wanted to cancel the meeting.', 'She expected to arrive after the team had planned to start.', 'She had already reached the venue.', 'She was taking everyone on the bus.', 'B', 'Taking a later bus explains why she asked the others to begin first.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000053'::uuid, 3, 'Read: “The workshop is free, but students must register by Tuesday because places are limited.” What can be inferred?', 'Free admission does not guarantee a place.', 'Students pay after Tuesday.', 'Only teachers may register.', 'The workshop is on Tuesday.', 'A', 'Registration is required even though there is no charge.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000054'::uuid, 4, 'Read: “Rinse the filter, fit it into the funnel, and then pour the mixture slowly.” Which happens immediately before pouring?', 'Rinse the filter.', 'Remove the funnel.', 'Heat the mixture.', 'Fit the filter into the funnel.', 'D', 'The instructions give the steps in that order.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000055'::uuid, 5, 'Read: “The runner slowed near the finish line, looking back before waving the other competitor onward.” Which word best describes the runner’s action?', 'Careless', 'Confused', 'Considerate', 'Impatient', 'C', 'The runner pays attention to the other competitor and encourages them.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000056'::uuid, 6, 'Choose the correct completion: Each of the three volunteers ___ a name badge.', 'have', 'has', 'are having', 'were having', 'B', 'Each takes a singular verb.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000057'::uuid, 7, 'Choose the correct completion: This bridge ___ in 1998.', 'was built', 'has build', 'is building', 'built it', 'A', 'Use the past simple passive for a completed past action on the bridge.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000058'::uuid, 8, 'Choose the correct completion: Our results were more reliable ___ we repeated the measurement.', 'unless', 'although', 'before', 'because', 'D', 'The second clause gives the reason.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000059'::uuid, 9, 'Choose the correct completion: I wish I ___ a map with me right now.', 'have', 'will have', 'had', 'had had', 'C', 'Use a past form after wish to describe an unreal present situation.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000060'::uuid, 10, 'Which sentence is a polite request for clarification?', 'You must repeat it now.', 'Could you explain what you mean by “final draft”?', 'I have explained everything.', 'That is definitely wrong.', 'B', 'Could you asks for clarification without making a demand.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000061'::uuid, 11, 'Listen to the message. What should students bring to the outdoor session?', 'A pencil and a water bottle.', 'A laptop and a charger.', 'A ruler and a towel.', 'A textbook and a camera.', 'A', 'The speaker mentions a pencil and a water bottle.', '/questions/pradita-tpa-2/listening-3.wav'),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000062'::uuid, 12, 'Listen to the conversation. Why does the speaker suggest calling the museum first?', 'The tickets are already sold out.', 'The bus route has changed.', 'The museum is closed all day.', 'The group may arrive after the last entry time.', 'D', 'The speaker is worried about the last entry time.', '/questions/pradita-tpa-2/listening-4.wav'),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000063'::uuid, 13, 'Listen to the conversation. What time does the group expect to reach the museum?', 'At about 2:30.', 'At about 3:00.', 'At about 3:40.', 'At about 4:30.', 'C', 'The speaker says they will probably arrive at about three forty.', '/questions/pradita-tpa-2/listening-4.wav'),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000064'::uuid, 14, 'Speaking practice: Explain aloud how you would handle a missed deadline. Which response combines accountability with a recovery plan?', '“I’d wait until somebody notices.”', '“I’d tell the team early, explain what remains and propose a realistic new deadline.”', '“Deadlines are always difficult.”', '“I’d blame the schedule.”', 'B', 'The response acknowledges the issue and proposes a clear next action.', null),
    (2, 'bahasa-inggris', 'a7300000-0000-4000-8000-000000000065'::uuid, 15, 'Speaking practice: Recommend a school improvement aloud. Which response gives a proposal and a way to assess it?', '“Add a quiet study room, then track how many students use it each week.”', '“The school should improve.”', '“Students often have homework.”', '“I liked my previous school.”', 'A', 'A concrete proposal and a measure make the idea testable.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000066'::uuid, 1, 'Tentukan suku berikutnya: 2, 5, 11, 23, 47, …', '72', '93', '97', '95', 'D', 'Aturannya kali dua lalu tambah satu.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000067'::uuid, 2, 'Tentukan bilangan berikutnya: 1, 4, 10, 19, 31, …', '43', '45', '46', '49', 'C', 'Selisih bertambah tiga: 3, 6, 9, 12, 15.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000068'::uuid, 3, 'Tidak ada anggota tim merah yang menjadi juri. Mira adalah juri. Apa kesimpulannya?', 'Mira anggota tim merah.', 'Mira bukan anggota tim merah.', 'Semua juri anggota tim biru.', 'Mira bukan anggota tim mana pun.', 'B', 'Keanggotaan tim merah dan peran juri tidak beririsan.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000069'::uuid, 4, 'Sebagian anggota klub musik juga anggota klub drama. Semua anggota klub drama mengikuti pertunjukan. Apa yang pasti benar?', 'Sebagian anggota klub musik mengikuti pertunjukan.', 'Semua anggota klub musik ikut pertunjukan.', 'Semua peserta adalah anggota klub drama.', 'Tidak ada anggota klub musik ikut pertunjukan.', 'A', 'Anggota yang berada di kedua klub pasti ikut pertunjukan.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000070'::uuid, 5, 'Rapat berlangsung hanya jika ruangan tersedia. Ruangan tidak tersedia. Apa kesimpulannya?', 'Rapat berlangsung.', 'Lokasi rapat pasti dipindah.', 'Ruangan tersedia di hari lain.', 'Rapat tidak berlangsung.', 'D', 'Ketersediaan ruangan adalah syarat perlu untuk rapat.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000071'::uuid, 6, 'Rina harus mulai sebelum Wawan. Dito mulai tepat sebelum Sari. Sari mulai sebelum Rina. Urutan mana yang sah?', 'Dito, Rina, Sari, Wawan', 'Sari, Dito, Rina, Wawan', 'Dito, Sari, Rina, Wawan', 'Wawan, Dito, Sari, Rina', 'C', 'Pasangan Dito–Sari harus berurutan dan mendahului Rina, yang mendahului Wawan.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000072'::uuid, 7, 'Empat kotak disusun vertikal. Biru di atas merah, hijau di bawah merah, dan kuning di atas biru. Kotak mana paling bawah?', 'Merah', 'Hijau', 'Biru', 'Kuning', 'B', 'Urutannya dari atas adalah kuning, biru, merah, hijau.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000073'::uuid, 8, 'Jika A=1, B=2, dan seterusnya, kode kata CAT adalah jumlah nilai hurufnya. Berapa kodenya?', '24', '20', '22', '26', 'A', 'C+A+T = 3+1+20.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000074'::uuid, 9, 'Manakah yang tidak termasuk kelompok berdasarkan sifat bilangan prima?', '11', '13', '17', '21', 'D', '21 dapat dibagi 3 dan 7. Ketiga pilihan lainnya prima.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000075'::uuid, 10, 'Pilih hubungan yang sepadan: termometer : suhu = stopwatch : …', 'jarak', 'tekanan', 'waktu', 'kecepatan', 'C', 'Keduanya menghubungkan alat dengan besaran yang diukur.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000076'::uuid, 11, 'A says the report is complete. B says a required section is missing. What should the team do first?', 'Accept A because A spoke first.', 'Check the report against the requirements.', 'Ask everyone to vote without checking.', 'Ignore B to avoid a disagreement.', 'B', 'A checklist allows the team to resolve the disagreement with evidence.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000077'::uuid, 12, 'Jadwal mendadak berubah dan tim belum diberi tahu. Apa tindakan paling efektif?', 'Konfirmasi jadwal baru, lalu sampaikan perubahan dan tugas yang terdampak.', 'Kirim jadwal yang belum terkonfirmasi.', 'Tunggu semua anggota menemukan sendiri.', 'Batalkan kegiatan sebelum menghubungi tim.', 'A', 'Konfirmasi mencegah kabar keliru dan komunikasi membantu penyesuaian.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000078'::uuid, 13, 'Satu anggota jarang berbicara saat rapat. Bagaimana membuka ruang kontribusi tanpa menekan dia?', 'Paksa dia menjawab pertama di depan semua orang.', 'Abaikan pendapatnya.', 'Anggap dia setuju tanpa bertanya.', 'Tawarkan giliran bicara atau pilihan memberi masukan tertulis.', 'D', 'Memberi pilihan menjaga kenyamanan dan memungkinkan masukan.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000079'::uuid, 14, 'Kamu menyadari keputusan timmu didasari asumsi yang salah. Apa respons terbaik?', 'Sembunyikan kesalahan.', 'Pertahankan keputusan agar terlihat konsisten.', 'Jelaskan asumsi yang salah dan usulkan revisi berdasarkan bukti.', 'Salahkan anggota lain.', 'C', 'Menjelaskan bukti baru membantu tim memperbaiki keputusan.', null),
    (2, 'psikotes-logika', 'a7300000-0000-4000-8000-000000000080'::uuid, 15, 'Saat mendapat dua tugas dengan tenggat sama dan kapasitas terbatas, langkah pertama yang paling membantu?', 'Pilih tugas secara acak.', 'Perkirakan durasi dan dampak, lalu komunikasikan prioritas serta kendalanya.', 'Janjikan keduanya tanpa memperkirakan waktu.', 'Tunggu tenggat berlalu.', 'B', 'Estimasi dan komunikasi membantu menentukan prioritas yang realistis.', null)
) as q(set_number, slug, id, position, prompt, a, b, c, d, answer, explanation, media)
cross join pradita_type t
join public.exam_sets e on e.exam_type_id = t.id and e.set_number = q.set_number
join public.practice_sections s on s.exam_set_id = e.id and s.slug = q.slug
on conflict (id) do nothing;

commit;
