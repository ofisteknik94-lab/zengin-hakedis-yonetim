-- Zengin İzolasyon Hakediş uygulaması için ortak veri alanı.
-- Bu tablo yalnızca Hakediş uygulamasına aittir; günlük rapor tablolarına dokunmaz.
create table if not exists public.hakedis_shared_state (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.hakedis_shared_state enable row level security;

drop policy if exists "public_read_hakedis_shared_state" on public.hakedis_shared_state;
create policy "public_read_hakedis_shared_state"
on public.hakedis_shared_state for select
to anon, authenticated
using (true);

drop policy if exists "public_insert_hakedis_shared_state" on public.hakedis_shared_state;
create policy "public_insert_hakedis_shared_state"
on public.hakedis_shared_state for insert
to anon, authenticated
with check (true);

drop policy if exists "public_update_hakedis_shared_state" on public.hakedis_shared_state;
create policy "public_update_hakedis_shared_state"
on public.hakedis_shared_state for update
to anon, authenticated
using (true)
with check (true);
