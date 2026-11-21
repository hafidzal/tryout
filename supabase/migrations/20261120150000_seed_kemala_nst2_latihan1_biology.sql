-- Cambridge IGCSE Biology 0610/11 (Core), May/June 2024.
-- Adapted for automatic scoring. Apply after the NST 2 catalog migration.
begin;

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

commit;
