# Deploy Tryout SMA Unggulan ke VPS

Satu container Node.js menyajikan React dan API Express. PostgreSQL, akun Auth, dan data peserta tetap berada di Supabase.

## Siapkan VPS

1. Pasang Docker Engine dan Docker Compose v2.30 atau lebih baru, lalu siapkan pengguna SSH yang dapat menjalankan Docker.
2. Buat direktori `/opt/tryout-app` yang dapat ditulis pengguna deploy. Salin `compose.yaml` dari repo ke direktori tersebut.
3. Salin `deploy/.env.production.example` menjadi `/opt/tryout-app/.env.production`, isi nilainya di VPS, dan batasi izin file ke `600`. Set `APP_ORIGIN` ke origin HTTPS persis seperti yang dibuka peserta, tanpa slash di akhir. Service-role key hanya diperlukan di file ini.
4. Arahkan DNS domain ke VPS. Atur reverse proxy yang sudah digunakan VPS untuk meneruskan permintaan ke `127.0.0.1:3001`. Jika menggunakan Caddy, pakai `deploy/Caddyfile.example` sebagai rujukan. Bila port 3001 sudah digunakan, atur `APP_HOST_PORT` di file `/opt/tryout-app/.env` dan samakan port reverse proxy.
5. Untuk GHCR private, login ke registry di VPS sebagai pengguna deploy dengan kredensial yang memiliki izin baca paket. Jalankan `docker login ghcr.io` secara interaktif. Setelah push image pertama, pastikan akun tersebut memiliki akses ke paket.

## Siapkan Supabase

- Gunakan instance yang sudah memuat katalog dan soal. Pada database yang sudah dipakai proyek ini, jalankan [migrasi pengamanan percobaan](../supabase/migrations/20261119120000_secure_practice_attempts.sql) sebelum mulai menggunakan image baru. Untuk sistem yang sudah aktif, lakukan migrasi dan pergantian backend dalam jendela maintenance yang sama. Workflow GitHub tidak menjalankan migrasi otomatis.
- Di Supabase Auth, atur Site URL ke origin HTTPS dan tambahkan URL `https://DOMAIN/auth/callback` ke Redirect URLs.
- Sebelum mengaktifkan webhook Scalev, jalankan [migrasi Scalev](../supabase/migrations/20261120120000_scalev_fulfillment.sql) di database production. Aktifkan SMTP dan gunakan [template OTP](templates/login-otp.html) untuk **Magic Link** dan **Confirm Signup**, agar akun baru yang belum mengonfirmasi email bisa memverifikasi kepemilikannya dengan kode.
- Untuk menerbitkan NST 2 Latihan 1, deploy versi aplikasi yang mendukung subtes tanpa soal, lalu jalankan [migrasi NST 2](../supabase/migrations/20261120130000_seed_kemala_nst2_latihan1.sql) di Supabase production. Migrasi ini menambahkan lima subtes dan bank soal English Test. Tidak ada perubahan pada variabel atau secret.
- Untuk menerbitkan Math Test NST 2 Latihan 1, deploy kode agar gambar soal tersedia, lalu jalankan [migrasi Math Test](../supabase/migrations/20261120140000_seed_kemala_nst2_latihan1_math.sql) setelah migrasi katalog NST 2.

- Untuk menerbitkan Biology Test NST 2 Latihan 1, deploy kode yang menyertakan gambar soal, lalu jalankan [migrasi Biology Test](../supabase/migrations/20261120150000_seed_kemala_nst2_latihan1_biology.sql) setelah migrasi katalog NST 2.

- Untuk menerbitkan Chemistry Test NST 2 Latihan 1, deploy kode yang menyertakan gambar soal, lalu jalankan [migrasi Chemistry Test](../supabase/migrations/20261120160000_seed_kemala_nst2_latihan1_chemistry.sql) setelah migrasi katalog NST 2.

- Untuk menerbitkan Physics Test NST 2 Latihan 1, deploy kode yang menyertakan gambar soal, lalu jalankan [migrasi Physics Test](../supabase/migrations/20261120170000_seed_kemala_nst2_latihan1_physics.sql) setelah migrasi katalog NST 2.

- Untuk menerbitkan NST 2 Latihan 2, deploy kode dengan aset soal, lalu jalankan [migrasi Latihan 2](../supabase/migrations/20261121100000_seed_kemala_nst2_latihan2.sql) setelah migrasi katalog NST 2. Math, Biology, Chemistry, dan Physics siap dikerjakan. English tampil sebagai Segera hadir.

- Untuk menerbitkan TES TPA Latihan 1 SMA Pradita Dirgantara, deploy aplikasi dan aset audio, lalu jalankan [migrasi Pradita](../supabase/migrations/20261121110000_seed_pradita_tes_tpa_latihan1.sql) di Supabase production.

- Untuk menambah soal Pradita Latihan 1 dan menerbitkan Latihan 2, deploy aset audio baru, lalu jalankan [migrasi perluasan Pradita](../supabase/migrations/20261121120000_expand_pradita_tes_tpa.sql) setelah migrasi Pradita pertama.

Untuk menerapkan kedelapan perubahan konten tersebut sekaligus lewat SQL Editor setelah deploy aset, jalankan [SQL gabungan rilis 21 November 2026](content-release-20261121.sql). File ini menjalankan perubahan dalam satu transaksi. Supabase CLI tetap menggunakan file individual dalam `supabase/migrations` untuk mencatat riwayat migrasi.

## Siapkan GitHub

Pada repository, buat environment `production`. Isi variabel dan secret berikut.

| Jenis | Nama | Nilai |
| --- | --- | --- |
| Variable | `VITE_SUPABASE_URL` | URL proyek Supabase |
| Variable | `VITE_SUPABASE_PUBLISHABLE_KEY` | Publishable key Supabase |
| Variable | `VITE_SCALEV_CHECKOUT_URL` | URL HTTPS produk atau link pembayaran Scalev yang membuka checkout |
| Variable | `VPS_HOST` | IP publik atau hostname VPS |
| Variable | `VPS_USER` | Pengguna SSH deploy |
| Variable | `VPS_PORT` | Port SSH, opsional. Default `22` |
| Variable | `VPS_PLATFORM` | Opsional. Default `linux/amd64`. Gunakan `linux/arm64` untuk VPS ARM64 |
| Secret | `VPS_SSH_KEY` | Private key khusus deployment |
| Secret | `VPS_KNOWN_HOSTS` | Entri host key SSH yang sudah dicocokkan dengan fingerprint dari konsol VPS |

Untuk port SSH nonstandar, format hostname di `known_hosts` adalah `[hostname]:port`. Tambahkan public key pasangannya ke akun deploy di VPS. Rahasia Supabase service-role tetap berada di VPS.

## Login admin tanpa pembelian

Untuk setiap admin, buat akun dengan email dan password di **Supabase → Authentication → Users**. Gunakan email yang mereka kuasai dan konfirmasikan emailnya saat membuat akun. Buat atau perbarui baris email yang sama di `allowed_participants`, dengan `role=admin` dan `is_active=true`. Gunakan huruf kecil untuk email. Admin masuk lewat `https://tryoutsma.my.id/admin/login` dengan password masing-masing. Pembayaran dan OTP tidak diperlukan untuk alur ini.

## Hubungkan checkout Scalev

1. Buat produk sekali bayar dan salin `variant_unique_id`. Minta email peserta sebagai email checkout. Atur redirect setelah bayar ke `https://tryoutsma.my.id/aktivasi`.
2. Isi `VITE_SCALEV_CHECKOUT_URL` di environment GitHub `production`. Di `/opt/tryout-app/.env.production`, isi `SCALEV_MODE=live`, `SCALEV_VARIANT_ID`, dan `SCALEV_WEBHOOK_SIGNING_SECRET`. Signing secret hanya diperlukan di VPS.
3. Setelah migrasi database dan deployment berjalan, daftarkan `https://tryoutsma.my.id/api/webhooks/scalev` di Scalev dan pilih `order.created` serta `payment.received`.
4. Bandingkan pesanan uji dari lingkungan test Scalev dengan baris `scalev_orders`. Pesanan lunas yang variannya cocok akan memperoleh `activated_at` setelah akun tersedia. Peserta kemudian meminta OTP dari halaman login.

Akses yang sudah dinonaktifkan oleh admin tidak diaktifkan ulang secara otomatis. Tinjau pesanan dengan `last_error = 'participant_inactive'` secara manual. Pesanan yang emailnya kosong, varian tidak cocok, atau memiliki beberapa baris produk juga perlu ditinjau manual. Refund belum mengubah hak akses otomatis. Lihat [panduan integrasi Scalev](https://dev.scalev.com/docs/sell-one-time-software-with-scalev).

## Uji lokal tanpa pembayaran

Jalankan Docker Desktop dan siapkan Supabase lokal dengan CLI.

```bash
npm run setup:local
npx supabase start --workdir .supabase-local
```

Buat `.env.development.local` dengan URL API, publishable key (atau anon key), dan secret server (atau service_role key) yang ditampilkan oleh Supabase lokal. Samakan `SUPABASE_URL` dan `VITE_SUPABASE_URL` ke URL lokal serta set `SUPABASE_PUBLISHABLE_KEY` dan `VITE_SUPABASE_PUBLISHABLE_KEY` ke key publik lokal. Simpan key server lokal di `SUPABASE_SERVICE_ROLE_KEY`. Set `APP_ORIGIN=http://localhost:3000`, `SCALEV_MODE=simulate`, dan `VITE_DEV_BYPASS_AUTH=false`. Mode simulasi hanya bisa dipakai di luar production dan memerlukan URL Supabase loopback di frontend serta backend.

File development ini diprioritaskan saat tes lokal, sehingga pengaturan yang sudah ada di `.env.local` bisa tetap disimpan. Set `VITE_SCALEV_CHECKOUT_URL=` di file development untuk menyembunyikan tombol checkout production saat simulasi.

Jalankan `npm run dev`, lalu di terminal kedua jalankan:

```bash
npm run simulate:payment -- peserta-uji@example.test
```

Simulasi mengirim pembayaran sebelum event pesanan dan mengulang satu event, sehingga keduanya ikut diuji. Tunggu beberapa detik, minta OTP dari halaman login lokal, lalu buka inbox lokal yang tercantum pada keluaran `supabase start`. Kode berasal dari email yang ditangkap secara lokal, jadi tidak perlu membeli produk atau mengirim lewat Sumopod. Katalog lokal memakai soal pratinjau. Setelah selesai, jalankan `npx supabase stop --workdir .supabase-local`.

## Deploy dan verifikasi

Push ke `main` atau jalankan workflow secara manual dari `main`. Workflow memeriksa format dan TypeScript, build image, push tag commit ke GHCR, lalu menjalankan Compose di VPS dan menunggu health check container. Jika penggantian gagal dan VPS memiliki catatan deployment sehat sebelumnya, skrip mencoba memasang kembali image sebelumnya. Pada deploy pertama yang gagal, periksa `docker compose logs app` dengan `APP_IMAGE` diisi tag yang gagal.

Setelah deployment pertama, jalankan smoke test login, buka katalog, simpan jawaban, submit, dan buka pembahasan melalui domain publik. Endpoint `/api/health` mengukur server HTTP. Alur peserta memverifikasi koneksi dan konfigurasi Supabase secara terpisah.

Perubahan kode masuk lewat push. Pembaruan `compose.yaml`, konfigurasi reverse proxy, dan migrasi database dikelola terpisah. Konten NST baru mengikuti data Supabase tanpa rebuild aplikasi.
