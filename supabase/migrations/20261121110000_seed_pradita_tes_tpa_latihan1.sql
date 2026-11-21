-- Original academic and reasoning practice for SMA Pradita Dirgantara.
begin;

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

commit;
