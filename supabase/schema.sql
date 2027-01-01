create extension if not exists pgcrypto;

create table destinasi (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  keterangan text,
  rating numeric(2,1) default 5.0,
  foto_url text,
  urutan int default 0,
  created_at timestamptz default now()
);

create table pemesanan (
  id uuid primary key default gen_random_uuid(),
  kode text unique not null,
  nama_pemesan text not null,
  no_wa text,
  tanggal_kunjungan date not null,
  jumlah int not null check (jumlah > 0),
  total int not null,
  status text default 'menunggu' check (status in ('menunggu','lunas','batal','terpakai')),
  created_at timestamptz default now()
);

create table pembayaran (
  id uuid primary key default gen_random_uuid(),
  pemesanan_id uuid references pemesanan(id) on delete cascade,
  metode text,
  jumlah int not null,
  status text default 'menunggu',
  created_at timestamptz default now()
);

create table ulasan (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  rating int check (rating between 1 and 5),
  komentar text,
  created_at timestamptz default now()
);

alter table destinasi enable row level security;
alter table pemesanan enable row level security;
alter table pembayaran enable row level security;
alter table ulasan enable row level security;

create policy "destinasi dibaca publik" on destinasi for select using (true);
create policy "ulasan dibaca publik" on ulasan for select using (true);
create policy "ulasan ditulis publik" on ulasan for insert with check (true);
create policy "pemesanan dibuat publik" on pemesanan for insert with check (true);
create policy "pemesanan dibaca publik" on pemesanan for select using (true);

insert into destinasi (nama, keterangan, rating, urutan) values
('Kolam Koi','Ribuan ikan warna-warni',4.9,1),
('Perahu Kanal','Menyusuri pohon sagu',4.8,2),
('Kuliner Sagu','Ikan bakar khas Pelang',4.9,3);

grant select on destinasi, ulasan, pemesanan to anon, authenticated;
grant insert on ulasan, pemesanan to anon, authenticated;
grant update on pemesanan to anon, authenticated;
create policy "pemesanan diupdate petugas" on pemesanan for update using (true) with check (true);
