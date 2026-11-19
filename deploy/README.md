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
- Untuk pembelian Clicky, verifikasi pembayaran terlebih dahulu, masukkan atau aktifkan email pada `allowed_participants`, dan pastikan email itu juga tersedia sebagai pengguna Supabase Auth. Form login memakai `shouldCreateUser: false`. Peserta aktif mendapat akses ke seluruh program aktif. Alur ini belum mengimpor transaksi atau mengirim magic link otomatis saat pembayaran.

## Siapkan GitHub

Pada repository, buat environment `production`. Isi variabel dan secret berikut.

| Jenis | Nama | Nilai |
| --- | --- | --- |
| Variable | `VITE_SUPABASE_URL` | URL proyek Supabase |
| Variable | `VITE_SUPABASE_PUBLISHABLE_KEY` | Publishable key Supabase |
| Variable | `VPS_HOST` | IP publik atau hostname VPS |
| Variable | `VPS_USER` | Pengguna SSH deploy |
| Variable | `VPS_PORT` | Port SSH, opsional. Default `22` |
| Variable | `VPS_PLATFORM` | Opsional. Default `linux/amd64`. Gunakan `linux/arm64` untuk VPS ARM64 |
| Secret | `VPS_SSH_KEY` | Private key khusus deployment |
| Secret | `VPS_KNOWN_HOSTS` | Entri host key SSH yang sudah dicocokkan dengan fingerprint dari konsol VPS |

Untuk port SSH nonstandar, format hostname di `known_hosts` adalah `[hostname]:port`. Tambahkan public key pasangannya ke akun deploy di VPS. Rahasia Supabase service-role tetap berada di VPS.

## Deploy dan verifikasi

Push ke `main` atau jalankan workflow secara manual dari `main`. Workflow memeriksa format dan TypeScript, build image, push tag commit ke GHCR, lalu menjalankan Compose di VPS dan menunggu health check container. Jika penggantian gagal dan VPS memiliki catatan deployment sehat sebelumnya, skrip mencoba memasang kembali image sebelumnya. Pada deploy pertama yang gagal, periksa `docker compose logs app` dengan `APP_IMAGE` diisi tag yang gagal.

Setelah deployment pertama, jalankan smoke test login, buka katalog, simpan jawaban, submit, dan buka pembahasan melalui domain publik. Endpoint `/api/health` mengukur server HTTP. Alur peserta memverifikasi koneksi dan konfigurasi Supabase secara terpisah.

Perubahan kode masuk lewat push. Pembaruan `compose.yaml`, konfigurasi reverse proxy, dan migrasi database dikelola terpisah. Konten NST baru mengikuti data Supabase tanpa rebuild aplikasi.
