# TravelBucket

PWA untuk menemukan destinasi, menyusun bucket list, menandai favorit, dan mencatat tempat yang sudah dikunjungi. Frontend dibuat dengan HTML/CSS/JavaScript, API memakai Express, dan data disimpan di Supabase.

## Jalankan aplikasi

1. Instal Node.js LTS jika belum ada.
2. Buka terminal VS Code di folder TravelBucket dan jalankan `npm install`.
3. Salin `.env.example` menjadi `.env`, lalu isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari Supabase Dashboard → Project Settings → API.
4. Jalankan `npm run dev`.
5. Buka `http://localhost:3001`.

Untuk database baru, jalankan `backend/db/schema.sql` di Supabase Dashboard → SQL Editor. Skrip itu membuat tabel, kebijakan akses, role admin, kategori, dan destinasi contoh. Untuk database yang sudah berisi data, jalankan hanya `backend/db/admin-destination-migration.sql`; tidak perlu menjalankan ulang schema awal. Konfigurasi frontend berada di `frontend/public/config.example.js`. Pastikan URL dan publishable/anon key di file itu sesuai proyek Supabase. Key publishable/anon memang digunakan browser; jangan pernah masukkan `service_role` key ke frontend.

`.env` berisi konfigurasi lokal dan dikecualikan oleh `.gitignore`. Jangan mengirim file tersebut ke GitHub. `.env.example` aman dibagikan karena hanya berisi nama variabel dan nilai contoh.

## Mode statis

Jika hanya memakai `python -m http.server`, halaman dapat ditampilkan, tetapi endpoint Express `/api` tidak berjalan. Untuk fitur sinkronisasi API, gunakan `npm run dev`.

## Struktur

Lihat [`docs/struktur-proyek.md`](docs/struktur-proyek.md). Aplikasi memuat PWA manifest dan service worker sehingga dapat dipasang ketika dibuka dari `localhost` atau HTTPS.

Pendaftaran membuat baris profil otomatis lewat trigger; akun dan password dikelola oleh Supabase Auth. Untuk mengaktifkan admin: buat akun biasa terlebih dahulu, jalankan migration admin jika database sudah ada, lalu promosikan akun pilihan melalui SQL Editor, misalnya `update public.profiles set role = 'admin' where email = 'emailmu@example.com';`. Masuk ulang setelah role diubah. Jangan memberikan role admin kepada akun umum.

## Deploy ke Vercel

Proyek ini sudah memiliki `vercel.json` yang menunjuk output statis ke `frontend/public`. Import repository TravelBucket di Vercel dengan Root Directory `./` dan Framework Preset `Other`, lalu deploy. Untuk endpoint Express, tambahkan Environment Variables `SUPABASE_URL` dan `SUPABASE_ANON_KEY` di Vercel. Setelah perubahan ini dikirim ke GitHub, jalankan Redeploy dari Vercel.
