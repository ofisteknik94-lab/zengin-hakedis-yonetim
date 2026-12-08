-- Hakediş uygulamasında şifre girişi olmadan erişim için.
-- Yalnızca hakedis_ tablolarını etkiler; günlük rapor tablolarına dokunmaz.
do $$
declare t text;
begin
  foreach t in array array['hakedis_sites','hakedis_progress_records','hakedis_invoices','hakedis_payments','hakedis_work_entries'] loop
    execute format('alter table public.%I alter column user_id drop not null', t);
    execute format('alter table public.%I alter column user_id drop default', t);
    execute format('drop policy if exists owner_all on public.%I', t);
    execute format('drop policy if exists hakedis_public_access on public.%I', t);
    execute format('create policy hakedis_public_access on public.%I for all to anon, authenticated using (true) with check (true)', t);
    execute format('grant select, insert, update, delete on public.%I to anon, authenticated', t);
  end loop;
end $$;

alter table public.hakedis_work_entries
  drop constraint if exists hakedis_work_entries_user_id_site_id_work_month_key;
alter table public.hakedis_work_entries
  add constraint hakedis_work_entries_site_month_key unique (site_id, work_month);

grant usage on schema public to anon, authenticated;
