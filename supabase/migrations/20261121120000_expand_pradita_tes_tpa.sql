-- Expand Pradita TES TPA Latihan 1 and add Latihan 2.
begin;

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
