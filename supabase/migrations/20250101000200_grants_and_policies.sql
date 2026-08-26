-- API role grants + completion of missing RLS policies.
--
-- The original schema.sql enables RLS and defines policies for `profiles` and
-- `tickets` only, and never issues table-level GRANTs. On current Supabase,
-- tables created by the `postgres` role do NOT automatically grant DML to the
-- `anon`/`authenticated` API roles, so PostgREST returns "permission denied".
-- It also leaves `companies`, `ticket_messages`, and `knowledge_base` with RLS
-- enabled but no policies, which locks out the documented client flows.
--
-- This migration is additive and idempotent-friendly: it grants the privileges
-- PostgREST needs (row access is still governed by RLS) and adds the missing
-- policies so the app's documented behaviour works securely.

-- 1. Grant privileges to the API roles. RLS still restricts which rows are visible.
grant usage on schema public to anon, authenticated, service_role;

grant select, insert, update, delete on all tables in schema public to authenticated;
grant select on all tables in schema public to anon;
grant all on all tables in schema public to service_role;

grant usage, select on all sequences in schema public to anon, authenticated, service_role;

-- Keep future tables consistent with the above.
alter default privileges in schema public
  grant select, insert, update, delete on tables to authenticated;
alter default privileges in schema public
  grant select on tables to anon;
alter default privileges in schema public
  grant all on tables to service_role;
alter default privileges in schema public
  grant usage, select on sequences to anon, authenticated, service_role;

-- 2. COMPANIES: authenticated users can see their own company; admins see all.
drop policy if exists "View own company or admin" on public.companies;
create policy "View own company or admin" on public.companies
  for select using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
      and (p.role = 'admin' or p.company_id = companies.id)
    )
  );

-- 3. TICKET MESSAGES: visible on accessible tickets; internal notes are admin-only.
drop policy if exists "View messages on accessible tickets" on public.ticket_messages;
create policy "View messages on accessible tickets" on public.ticket_messages
  for select using (
    (
      is_internal = false
      or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
    )
    and exists (
      select 1 from public.tickets t
      where t.id = ticket_messages.ticket_id
      and (
        exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
        or exists (
          select 1 from public.profiles p
          where p.id = auth.uid() and p.role = 'client' and p.company_id = t.company_id
        )
      )
    )
  );

drop policy if exists "Create messages on accessible tickets" on public.ticket_messages;
create policy "Create messages on accessible tickets" on public.ticket_messages
  for insert with check (
    user_id = auth.uid()
    and (
      is_internal = false
      or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
    )
    and exists (
      select 1 from public.tickets t
      where t.id = ticket_messages.ticket_id
      and (
        exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
        or exists (
          select 1 from public.profiles p
          where p.id = auth.uid() and p.role = 'client' and p.company_id = t.company_id
        )
      )
    )
  );

-- 4. KNOWLEDGE BASE: public articles are readable by everyone; admins manage all.
drop policy if exists "Public KB articles are readable" on public.knowledge_base;
create policy "Public KB articles are readable" on public.knowledge_base
  for select using (
    is_public = true
    or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
  );

drop policy if exists "Admins manage KB" on public.knowledge_base;
create policy "Admins manage KB" on public.knowledge_base
  for all
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));
