-- Cambridge IGCSE Mathematics 0580/11 (Core), May/June 2024.
-- Adapted for automatic scoring. Apply after the NST 2 catalog migration.
begin;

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

commit;
