-- 1. Crear el Bucket de Almacenamiento
-- Nota: Esto requiere permisos de superusuario o hacerlo desde el panel de Supabase si falla.
insert into storage.buckets (id, name, public)
values ('ticket-attachments', 'ticket-attachments', true)
on conflict (id) do nothing;

-- 2. Políticas de Seguridad para el Storage (Permitir subidas a usuarios autenticados)
create policy "Permitir subidas a usuarios autenticados"
on storage.objects for insert
with check ( bucket_id = 'ticket-attachments' and auth.role() = 'authenticated' );

create policy "Permitir ver archivos a todos (bucket publico)"
on storage.objects for select
using ( bucket_id = 'ticket-attachments' );

-- 3. Actualizar Tablas para soportar adjuntos
alter table tickets 
add column if not exists attachments text[];

alter table ticket_messages 
add column if not exists attachments text[];
