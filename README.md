# Tryout SMA Unggulan

Platform tryout berbasis React, Vite, Express, dan Supabase.

Untuk production, ikuti [panduan Docker dan deploy VPS](deploy/README.md).

## Menjalankan proyek

1. Salin `.env.example` menjadi `.env.local`, lalu isi kredensial Supabase.
2. Jalankan seluruh migrasi di folder `supabase/migrations/` secara berurutan melalui Supabase CLI atau SQL Editor.
3. Instal dependensi dengan `npm install`.
4. Jalankan `npm run dev`.

Untuk mengembangkan tampilan dashboard tanpa autentikasi, tambahkan `VITE_DEV_BYPASS_AUTH=true` ke `.env.local`, lalu jalankan ulang server. Flag ini hanya aktif pada `npm run dev`; build production tetap selalu memerlukan login.

Sistem tidak menggunakan data jawaban benar di klien selama latihan berlangsung. Jawaban diperiksa oleh fungsi PostgreSQL saat peserta menyelesaikan percobaan.

## Struktur katalog ujian

Migrasi `20261119000000_exam_hierarchy.sql` menambahkan struktur bertingkat tanpa mengisi data:

- `exam_programs`: katalog utama, seperti TES Kemala atau TES Taruna.
- `exam_types`: jenis tes di bawah katalog, seperti NST 1, NST 2, atau TPA.
- `exam_sets`: edisi latihan bernomor untuk jenis tes.
- `practice_sections`: bagian di dalam edisi latihan. Tabel ini tetap menjadi induk soal, jadi `questions.section_id` dan `practice_attempts.section_id` yang sudah ada tetap berlaku.

Jalankan migrasi baru setelah migrasi yang sudah ada. Setelah itu, isi baris katalog dan bagian tes sendiri di Supabase. Baris kategori lama tetap tersimpan dengan `exam_set_id` kosong sampai dipindahkan ke katalog baru.

Jika soal lama harus masuk ke TES Kemala → NST 1 → Latihan 1, jalankan `supabase/seeds/link_legacy_questions_to_kemala_nst1_latihan1.sql` setelah seed katalog. Script ini memindahkan relasi `questions.section_id` berdasarkan slug kategori yang sama; isi soal tidak diduplikasi.

Migrasi awal hanya membuat tabel dan kategori. Bank soal pratinjau ada di `20261118000002_seed_preview_questions.sql`; jalankan file ini di SQL Editor untuk mengisi 10 soal contoh per kategori. Semua teks soal diberi label `[PRATINJAU]`.

## Pengelolaan peserta

Daftarkan email peserta di Supabase Auth dan aktifkan aksesnya pada tabel `allowed_participants`. Panel impor CSV masih dalam pengembangan.
