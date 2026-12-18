# Sahabat Belajar Online (V3)

Aplikasi belajar online kelas 5 dan 6 SD dengan login, bank soal cloud, nilai lintas perangkat, dan panel admin. Frontend statis dipublikasikan di GitHub Pages; autentikasi dan database memakai Supabase.

## Fitur
- Login dan pendaftaran akun siswa melalui email/password.
- Pilihan kelas 5/6 dan semester 1/2.
- Mata pelajaran: IPAS, Matematika, Bahasa Jawa, Bahasa Inggris, Bahasa Indonesia, Adab, Pendidikan Pancasila.
- Latihan harian, Ulangan Harian, STS, dan SAS.
- Nilai serta riwayat tersimpan pada database online dan terhubung ke akun siswa.
- Admin dapat menambah dan menghapus soal; semua siswa melihat bank soal yang sama.
- Admin dapat melihat ringkasan riwayat hasil seluruh siswa.

## A. Siapkan Supabase
1. Buka https://supabase.com dan buat project baru.
2. Simpan password database dengan aman.
3. Buka menu **SQL Editor** pada dashboard Supabase.
4. Buka file `supabase-setup.sql`, salin seluruh isinya, lalu jalankan di SQL Editor.
5. Daftarkan akun orang tua/admin melalui aplikasi setelah frontend dipasang (atau sementara pasang frontend terlebih dahulu).
6. Setelah akun admin terdaftar, kembali ke SQL Editor dan jalankan perintah berikut dengan email akun admin Anda:

```sql
update public.profiles
set role = 'admin'
where email = 'EMAIL_ADMIN_ANDA';
```

7. Buka **Project Settings → API** (atau **Data API** pada dashboard versi baru), salin **Project URL** dan **anon/public key**. Gunakan hanya anon/public key di frontend. Jangan pernah menaruh `service_role` key di GitHub atau kode browser.

## B. Hubungkan frontend
1. Buka `index.html`.
2. Cari dua baris berikut di bagian awal script:

```js
const SUPABASE_URL='GANTI_DENGAN_SUPABASE_PROJECT_URL';
const SUPABASE_ANON_KEY='GANTI_DENGAN_SUPABASE_ANON_KEY';
```

3. Ganti dengan Project URL dan anon/public key dari Supabase.
4. Simpan file.

## C. Publikasikan dengan GitHub Pages
1. Buat repository GitHub baru, misalnya `sahabat-belajar`.
2. Unggah `index.html` ke root repository. Unggah juga `supabase-setup.sql` dan `README.md` agar mudah dikelola.
3. Buka **Settings → Pages**.
4. Pada **Build and deployment**, pilih **Deploy from a branch**, branch `main`, folder `/ (root)`, lalu Save.
5. Tunggu proses selesai. GitHub akan memberikan alamat situs `https://USERNAME.github.io/sahabat-belajar/`.
6. Pada Supabase, buka **Authentication → URL Configuration**. Masukkan URL GitHub Pages sebagai **Site URL** dan tambahkan juga ke **Redirect URLs**. Contoh: `https://USERNAME.github.io/sahabat-belajar/**`.

## D. Cara menggunakan
- Siswa membuka alamat web, mendaftar dengan email dan password, lalu login.
- Admin login dengan akun yang role-nya sudah diubah menjadi `admin`.
- Admin membuka menu **Admin** untuk menambah soal. Pilih kelas, semester, mata pelajaran, topik, pertanyaan, empat pilihan, jawaban benar, dan pembahasan.
- Soal yang ditambahkan akan tersedia online untuk siswa pada kombinasi kelas/semester/mapel yang sesuai.
- Hasil latihan disimpan otomatis ke akun yang sedang login.

## Keamanan dan catatan penting
- RLS (Row Level Security) diaktifkan pada tabel. Siswa hanya dapat membaca dan menambahkan hasil miliknya; admin dapat membaca semua hasil dan mengelola bank soal.
- Jangan membagikan `service_role` key. Kode browser hanya boleh menggunakan anon/public key.
- Untuk produksi, aktifkan verifikasi email dan atur kebijakan password di Supabase Authentication.
- Admin ditetapkan secara manual melalui SQL oleh pemilik project. Jangan memberikan akses SQL admin kepada siswa.
- Versi ini menggunakan frontend statis dan Supabase. Tidak memerlukan server Node.js tersendiri.
- Daftar topik saat ini berupa kerangka awal. Materi/soal belum merupakan materi resmi SDIT Salsabila Baiturrahman. Tambahkan soal berdasarkan ATP, modul ajar, buku, dan kisi-kisi sekolah.
- Contoh soal awal hanya tersedia untuk beberapa mapel kelas 5 semester 1. Kelas 6 dan semester lain siap digunakan setelah admin mengisi bank soalnya.

## File
- `index.html` — aplikasi web.
- `supabase-setup.sql` — struktur tabel, trigger profil, RLS, indeks, dan beberapa soal contoh.
