-- Bank soal pratinjau. Jalankan sekali di SQL Editor; aman dijalankan ulang.
-- Hapus baris dengan question_text berawalan [PRATINJAU] saat mengganti materi contoh.
with bank(slug, question_text, option_a, option_b, option_c, option_d, option_e, correct_option, explanation, n) as (
  values
  ('verbal','[PRATINJAU] Sinonim kata “cermat” adalah …','ceroboh','teliti','lambat','keras','singkat','B','Cermat berarti teliti dan berhati-hati.',1),
  ('verbal','[PRATINJAU] Antonim kata “optimistis” adalah …','pesimistis','percaya diri','berani','tenang','yakin','A','Optimistis berarti memiliki harapan baik; lawannya pesimistis.',2),
  ('verbal','[PRATINJAU] Buku : membaca = musik : …','menari','mendengar','melukis','menulis','berlari','B','Buku dibaca, sedangkan musik didengar.',3),
  ('verbal','[PRATINJAU] Kalimat yang paling efektif adalah …','Para siswa-siswa sedang belajar.','Kami akan membahas mengenai rencana itu.','Mereka hadir tepat waktu.','Pemandangan itu sangat indah sekali.','Ia naik ke atas panggung.','C','Kalimat ini tidak mengandung kata berulang atau berlebihan.',4),
  ('verbal','[PRATINJAU] Ungkapan “besar kepala” berarti …','sombong','cerdas','kuat','berani','ramah','A','Besar kepala adalah ungkapan untuk sifat sombong.',5),
  ('verbal','[PRATINJAU] Bentuk kata baku yang tepat adalah …','analisa','apotek','ijin','resiko','nasehat','B','Bentuk baku: apotek, analisis, izin, risiko, dan nasihat.',6),
  ('verbal','[PRATINJAU] “Ia tetap tenang ___ situasinya sulit.” Kata hubung yang tepat adalah …','karena','meskipun','agar','sehingga','supaya','B','Meskipun menghubungkan dua keadaan yang berlawanan.',7),
  ('verbal','[PRATINJAU] Pernyataan yang berupa fakta adalah …','Kopi adalah minuman paling nikmat.','Pantai itu sangat indah.','Air membeku pada suhu 0°C.','Film ini membosankan.','Buku itu sebaiknya dibaca semua orang.','C','Suhu beku air dapat diuji dan dibuktikan.',8),
  ('verbal','[PRATINJAU] Sinonim kata “kendala” adalah …','bantuan','hambatan','kesempatan','keberhasilan','kebutuhan','B','Kendala adalah sesuatu yang menghambat kegiatan atau rencana.',9),
  ('verbal','[PRATINJAU] Penulisan tanda baca yang tepat adalah …','Ibu berkata “Pulanglah sebelum gelap”.','Ibu berkata, “Pulanglah sebelum gelap.”','Ibu berkata “Pulanglah, sebelum gelap.”','Ibu, berkata “Pulanglah sebelum gelap.”','Ibu berkata, “Pulanglah sebelum gelap”.','B','Tanda koma mendahului kutipan dan titik berada di dalam tanda petik.',10),
  ('kemampuan','[PRATINJAU] Semua peserta membawa kartu. Rani adalah peserta. Kesimpulannya …','Rani membawa kartu.','Rani panitia.','Semua pembawa kartu adalah peserta.','Rani tidak hadir.','Tidak dapat disimpulkan.','A','Karena semua peserta membawa kartu dan Rani peserta, Rani membawa kartu.',1),
  ('kemampuan','[PRATINJAU] Pola angka 2, 5, 8, 11, … dilanjutkan dengan …','12','13','14','15','16','C','Setiap angka bertambah 3.',2),
  ('kemampuan','[PRATINJAU] Jika hari ini Senin, tiga hari lagi adalah …','Selasa','Rabu','Kamis','Jumat','Sabtu','C','Tiga hari setelah Senin adalah Kamis.',3),
  ('kemampuan','[PRATINJAU] Yang tidak sekelompok adalah …','segitiga','persegi','lingkaran','kubus','persegi panjang','D','Kubus adalah bangun ruang; lainnya bangun datar.',4),
  ('kemampuan','[PRATINJAU] A lebih tinggi dari B. B lebih tinggi dari C. Siapa paling tinggi?','A','B','C','A dan B','Tidak diketahui','A','Urutannya A, B, lalu C.',5),
  ('kemampuan','[PRATINJAU] Dita di depan Raka, Raka di depan Seno. Siapa di tengah?','Dita','Raka','Seno','Tidak ada','Tidak diketahui','B','Urutannya Dita, Raka, Seno.',6),
  ('kemampuan','[PRATINJAU] Pola huruf A, C, E, G, … dilanjutkan dengan …','H','I','J','K','L','B','Pola melompati satu huruf.',7),
  ('kemampuan','[PRATINJAU] Semua buku di rak ini baru. Sebagian buku baru berwarna merah. Kesimpulan tepat …','Semua buku merah ada di rak.','Sebagian buku di rak merah.','Buku merah pasti baru.','Warna buku di rak tidak dapat dipastikan.','Tidak ada buku merah.','D','Informasi tidak menghubungkan buku merah tertentu dengan buku di rak.',8),
  ('kemampuan','[PRATINJAU] Jika lampu merah menyala, kendaraan berhenti. Kendaraan tidak berhenti. Maka …','lampu merah menyala','lampu merah tidak menyala','kendaraan berjalan cepat','jalan kosong','tidak dapat disimpulkan','B','Dari aturan tersebut, kendaraan yang tidak berhenti berarti lampu merah tidak menyala.',9),
  ('kemampuan','[PRATINJAU] Dokter : rumah sakit = guru : …','kantor','pasar','sekolah','stasiun','kebun','C','Dokter bekerja di rumah sakit; guru bekerja di sekolah.',10),
  ('numerik','[PRATINJAU] 25% dari 80 adalah …','15','20','25','30','35','B','25% adalah seperempat; seperempat dari 80 adalah 20.',1),
  ('numerik','[PRATINJAU] Hasil 48 ÷ 6 + 7 adalah …','8','11','15','18','55','C','Kerjakan pembagian dulu: 8 + 7 = 15.',2),
  ('numerik','[PRATINJAU] Buku seharga Rp40.000 mendapat diskon 10%. Harga akhirnya …','Rp30.000','Rp34.000','Rp36.000','Rp38.000','Rp39.000','C','Diskonnya Rp4.000, sehingga harga akhir Rp36.000.',3),
  ('numerik','[PRATINJAU] Pola 3, 6, 12, 24, … dilanjutkan dengan …','27','36','42','48','54','D','Setiap angka dikalikan 2.',4),
  ('numerik','[PRATINJAU] Rata-rata 6, 8, dan 10 adalah …','7','8','9','10','12','B','Jumlah 24 dibagi 3 sama dengan 8.',5),
  ('numerik','[PRATINJAU] Kelas berisi 12 siswa perempuan dan 18 siswa laki-laki. Jumlahnya …','20','24','28','30','32','D','Jumlahnya 12 + 18 = 30 siswa.',6),
  ('numerik','[PRATINJAU] Lima pensil seharga Rp15.000. Harga satu pensil …','Rp2.000','Rp2.500','Rp3.000','Rp3.500','Rp4.000','C','Rp15.000 dibagi 5 adalah Rp3.000.',7),
  ('numerik','[PRATINJAU] 0,75 sama dengan …','1/2','2/3','3/4','4/5','5/6','C','0,75 = 75/100 = 3/4.',8),
  ('numerik','[PRATINJAU] Perjalanan 08.30 sampai 10.00 berlangsung selama …','1 jam','1 jam 15 menit','1 jam 30 menit','1 jam 45 menit','2 jam','C','Dari 08.30 ke 10.00 adalah 1 jam 30 menit.',9),
  ('numerik','[PRATINJAU] Nilai 7² − 3² adalah …','4','10','28','40','58','D','49 − 9 = 40.',10)
), target as (
  select s.id as section_id, b.* from bank b join public.practice_sections s on s.slug=b.slug
)
insert into public.questions(section_id,question_text,option_a,option_b,option_c,option_d,option_e,correct_option,explanation)
select t.section_id,t.question_text,t.option_a,t.option_b,t.option_c,t.option_d,t.option_e,t.correct_option,t.explanation
from target t
where not exists (select 1 from public.questions q where q.section_id=t.section_id and q.question_text=t.question_text);
