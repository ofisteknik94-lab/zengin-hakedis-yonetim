-- Hakediş uygulamasının bütün bilgisayarlarda ortak kullanacağı tek kayıt.
-- Supabase SQL Editor'de bir kez çalıştırın.
create table if not exists public.hakedis_app_state (
  id integer primary key check (id = 1),
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.hakedis_app_state enable row level security;

drop policy if exists "Public read shared hakedis state" on public.hakedis_app_state;
create policy "Public read shared hakedis state"
on public.hakedis_app_state for select
to anon
using (true);

drop policy if exists "Public insert shared hakedis state" on public.hakedis_app_state;
create policy "Public insert shared hakedis state"
on public.hakedis_app_state for insert
to anon
with check (id = 1);

drop policy if exists "Public update shared hakedis state" on public.hakedis_app_state;
create policy "Public update shared hakedis state"
on public.hakedis_app_state for update
to anon
using (id = 1)
with check (id = 1);

grant select, insert, update on public.hakedis_app_state to anon;
