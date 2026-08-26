-- Storage bucket for ticket attachments + attachment columns.
-- Source: storage_and_db_update.sql. Converted into a Supabase migration.

-- 1. Create the storage bucket for ticket attachments (public).
insert into storage.buckets (id, name, public)
values ('ticket-attachments', 'ticket-attachments', true)
on conflict (id) do nothing;

-- 2. Storage security policies (allow authenticated uploads, public reads).
--    Guarded so re-running the migration locally does not error on duplicates.
do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
    and policyname = 'Permitir subidas a usuarios autenticados'
  ) then
    create policy "Permitir subidas a usuarios autenticados"
    on storage.objects for insert
    with check ( bucket_id = 'ticket-attachments' and auth.role() = 'authenticated' );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
    and policyname = 'Permitir ver archivos a todos (bucket publico)'
  ) then
    create policy "Permitir ver archivos a todos (bucket publico)"
    on storage.objects for select
    using ( bucket_id = 'ticket-attachments' );
  end if;
end $$;

-- 3. Add attachment columns to tickets and messages.
alter table tickets
add column if not exists attachments text[];

alter table ticket_messages
add column if not exists attachments text[];
