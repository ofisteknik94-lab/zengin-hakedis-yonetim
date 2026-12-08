-- Hakediş Yönetim tabloları: günlük rapor uygulamasının mevcut tablolarına dokunmaz.
create extension if not exists pgcrypto;

create table if not exists public.hakedis_sites (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null, region text, client text, contract_amount numeric(14,2) default 0,
 start_date date, end_date date, status text not null default 'Aktif',
 note text, created_at timestamptz not null default now()
);
create table if not exists public.hakedis_progress_records (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 site_id uuid not null references public.hakedis_sites(id) on delete cascade,
 record_date date not null, period text, progress_no text not null,
 amount numeric(14,2) not null default 0,
 status text not null default 'Hazırlanıyor', note text,
 created_at timestamptz not null default now()
);
create table if not exists public.hakedis_invoices (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 site_id uuid not null references public.hakedis_sites(id) on delete cascade,
 progress_id uuid references public.hakedis_progress_records(id) on delete set null,
 invoice_date date not null, invoice_no text not null,
 invoice_type text not null check (invoice_type in ('İşçilik','Malzeme','Diğer')),
 net_amount numeric(14,2) not null default 0,
 vat_rate numeric(5,2) not null default 20,
 gross_amount numeric(14,2) not null default 0,
 note text, created_at timestamptz not null default now()
);
create table if not exists public.hakedis_payments (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 site_id uuid not null references public.hakedis_sites(id) on delete cascade,
 invoice_id uuid references public.hakedis_invoices(id) on delete set null,
 payment_date date not null, amount numeric(14,2) not null,
 method text, note text, created_at timestamptz not null default now()
);
create table if not exists public.hakedis_work_entries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 site_id uuid not null references public.hakedis_sites(id) on delete cascade,
 work_month date not null,
 work_days numeric(8,2) default 0,
 wage_units numeric(10,2) default 0,
 average_wage numeric(14,2) default 0,
 material_cost numeric(14,2) default 0,
 other_cost numeric(14,2) default 0,
 note text, created_at timestamptz not null default now(),
 unique(user_id,site_id,work_month)
);
create index if not exists hakedis_invoices_user_date_idx on public.hakedis_invoices(user_id,invoice_date);
create index if not exists hakedis_payments_user_date_idx on public.hakedis_payments(user_id,payment_date);
create index if not exists hakedis_progress_user_date_idx on public.hakedis_progress_records(user_id,record_date);

alter table public.hakedis_sites enable row level security;
alter table public.hakedis_progress_records enable row level security;
alter table public.hakedis_invoices enable row level security;
alter table public.hakedis_payments enable row level security;
alter table public.hakedis_work_entries enable row level security;

do $$ declare t text; begin
 foreach t in array array['hakedis_sites','hakedis_progress_records','hakedis_invoices','hakedis_payments','hakedis_work_entries'] loop
  execute format('drop policy if exists "owner_all" on public.%I',t);
  execute format('create policy "owner_all" on public.%I for all using (auth.uid() = user_id) with check (auth.uid() = user_id)',t);
 end loop;
end $$;
