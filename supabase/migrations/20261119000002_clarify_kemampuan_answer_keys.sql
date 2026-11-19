update public.questions as q
set question_text = v.revised
from (values
  ('Perhatikan hubungan antara bentuk luar dan bentuk dalam. Pasangan bangun manakah yang mengikuti hubungan yang sama?', 'Bentuk dalam adalah versi lebih kecil dari bentuk luar. Pilihan manakah yang mengikuti pola itu dengan bangun yang memiliki tiga sisi lurus?'),
  ('Lingkaran berpasangan dengan tabung. Bangun ruang manakah yang berpasangan dengan persegi panjang?', 'Lingkaran adalah alas tabung pada gambar. Bangun ruang manakah yang memiliki persegi panjang sebagai alasnya?')
) as v(original, revised)
where q.section_id = '5f5620ad-6202-4093-ae74-ba51fcad34ee' and q.question_text = v.original;
