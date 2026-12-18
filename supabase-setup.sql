-- SAHABAT BELAJAR: jalankan seluruh SQL ini di Supabase Dashboard > SQL Editor.
-- Tabel profil: akun baru otomatis menjadi siswa.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  role text not null default 'student' check (role in ('student','admin')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id,email,display_name,role)
  values (new.id,new.email,coalesce(new.raw_user_meta_data->>'display_name',split_part(new.email,'@',1)),'student');
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  grade int not null check (grade in (5,6)),
  semester int not null check (semester in (1,2)),
  subject_id text not null check (subject_id in ('ipas','mtk','jawa','inggris','indo','adab','pkn')),
  topic_index int not null default 0,
  question text not null,
  options jsonb not null check (jsonb_typeof(options)='array' and jsonb_array_length(options)=4),
  correct_index int not null check (correct_index between 0 and 3),
  explanation text default '',
  is_active boolean not null default true,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  subject_id text not null,
  grade int not null check (grade in (5,6)),
  semester int not null check (semester in (1,2)),
  mode text not null,
  score int not null check (score between 0 and 100),
  total_questions int not null,
  correct_answers int not null,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.questions enable row level security;
alter table public.results enable row level security;

-- Helper role check; security definer avoids recursive RLS on profiles.
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin');
$$;

-- Profiles: user can read/update only own non-role fields; admin can read all profiles.
drop policy if exists "profile read own or admin" on public.profiles;
create policy "profile read own or admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.is_admin());
-- Tidak ada policy UPDATE untuk profil dari browser agar siswa tidak dapat mengubah role sendiri.

-- Authenticated users can read active question bank; only admin can manage it.
drop policy if exists "authenticated read active questions" on public.questions;
create policy "authenticated read active questions" on public.questions for select to authenticated
using (is_active = true or public.is_admin());
drop policy if exists "admin insert questions" on public.questions;
create policy "admin insert questions" on public.questions for insert to authenticated
with check (public.is_admin());
drop policy if exists "admin update questions" on public.questions;
create policy "admin update questions" on public.questions for update to authenticated
using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin delete questions" on public.questions;
create policy "admin delete questions" on public.questions for delete to authenticated
using (public.is_admin());

-- Siswa hanya dapat membaca/menambah hasil miliknya. Admin dapat membaca seluruh hasil.
drop policy if exists "read own results or admin" on public.results;
create policy "read own results or admin" on public.results for select to authenticated
using (user_id = auth.uid() or public.is_admin());
drop policy if exists "insert own results" on public.results;
create policy "insert own results" on public.results for insert to authenticated
with check (user_id = auth.uid());

-- Indeks untuk pencarian soal dan riwayat.
create index if not exists questions_filter_idx on public.questions(grade,semester,subject_id,is_active);
create index if not exists results_user_date_idx on public.results(user_id,created_at desc);

-- PENTING: setelah membuat akun pertama, jadikan akun orang tua/admin dengan mengganti email berikut.
-- Jalankan baris UPDATE ini secara terpisah setelah akun terdaftar.
-- update public.profiles set role='admin' where email='EMAIL_ADMIN_ANDA';

-- Contoh soal awal kelas 5 semester 1. Bisa dihapus/diedit oleh admin dari aplikasi.
insert into public.questions (grade,semester,subject_id,topic_index,question,options,correct_index,explanation)
values
(5,1,'ipas',0,'Makhluk hidup yang dapat membuat makanannya sendiri disebut ...','["Konsumen","Produsen","Pengurai","Predator"]'::jsonb,1,'Produsen seperti tumbuhan hijau dapat membuat makanan sendiri melalui fotosintesis.'),
(5,1,'ipas',0,'Hubungan makan dan dimakan antarmakhluk hidup disebut ...','["Siklus air","Rantai makanan","Daur hidup","Adaptasi"]'::jsonb,1,'Rantai makanan menunjukkan perpindahan energi melalui proses makan dan dimakan.'),
(5,1,'mtk',0,'Hasil dari 125 + 275 × 2 adalah ...','["800","675","550","400"]'::jsonb,1,'Kerjakan perkalian dahulu: 275 × 2 = 550, lalu 550 + 125 = 675.'),
(5,1,'mtk',1,'FPB dari 12 dan 18 adalah ...','["2","3","6","9"]'::jsonb,2,'Faktor persekutuan terbesar dari 12 dan 18 adalah 6.'),
(5,1,'jawa',1,'Bahasa krama dari kata mangan adalah ...','["Turu","Nedha","Lunga","Mlaku"]'::jsonb,1,'Nedha merupakan bentuk krama untuk mangan.'),
(5,1,'inggris',0,'What is the correct greeting in the morning?','["Good night","Good morning","Good evening","Goodbye"]'::jsonb,1,'Good morning digunakan untuk menyapa seseorang pada pagi hari.'),
(5,1,'indo',0,'Gagasan utama yang dibahas dalam sebuah paragraf disebut ...','["Kalimat penjelas","Ide pokok","Judul buku","Kesimpulan"]'::jsonb,1,'Ide pokok merupakan inti pembahasan sebuah paragraf.'),
(5,1,'adab',4,'Ketika guru sedang menjelaskan pelajaran, sikap yang baik adalah ...','["Berbicara sendiri","Mendengarkan dengan baik","Bermain","Mengganggu teman"]'::jsonb,1,'Mendengarkan guru merupakan salah satu bentuk adab ketika belajar.'),
(5,1,'pkn',0,'Sila ketiga Pancasila berbunyi ...','["Ketuhanan Yang Maha Esa","Kemanusiaan yang adil dan beradab","Persatuan Indonesia","Keadilan sosial"]'::jsonb,2,'Sila ketiga Pancasila adalah Persatuan Indonesia.')
on conflict do nothing;
