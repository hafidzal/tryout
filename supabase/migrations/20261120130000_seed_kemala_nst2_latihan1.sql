-- Cambridge IGCSE ESL 0510/11, May/June 2024. Adapted for automatic scoring.
begin;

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

commit;
