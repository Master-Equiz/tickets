-- Seed data for local development.
-- Includes the admin bootstrap from create_admin.sql plus a small demo dataset
-- (company, knowledge-base article) so the local stack is immediately usable.

-- Activar la extensión para encriptar contraseñas (si no está activa)
create extension if not exists "pgcrypto";

-- 1. Bootstrap the support admin user (source: create_admin.sql).
DO $$
DECLARE
  new_user_id uuid := uuid_generate_v4();
BEGIN
  -- Verificar si el usuario ya existe
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE email = 'mastex.soporte@gmail.com') THEN

    -- Insertar en auth.users
    INSERT INTO auth.users (
      instance_id,
      id,
      aud,
      role,
      email,
      encrypted_password,
      email_confirmed_at,
      raw_app_meta_data,
      raw_user_meta_data,
      created_at,
      updated_at,
      confirmation_token,
      email_change,
      email_change_token_new,
      recovery_token
    ) VALUES (
      '00000000-0000-0000-0000-000000000000',
      new_user_id,
      'authenticated',
      'authenticated',
      'mastex.soporte@gmail.com',
      crypt('*Colombia2025--', gen_salt('bf')), -- Encriptar contraseña
      now(), -- Confirmar email automáticamente
      '{"provider":"email","providers":["email"]}',
      '{"full_name":"Soporte Mastex"}',
      now(),
      now(),
      '',
      '',
      '',
      ''
    );

    -- El trigger 'on_auth_user_created' se ejecutará automáticamente y creará el perfil como 'client'.
    -- Ahora lo actualizamos a 'admin'.
    UPDATE public.profiles
    SET role = 'admin'
    WHERE id = new_user_id;

  ELSE
    -- Si el usuario ya existe, asegurarnos de que sea admin
    UPDATE public.profiles
    SET role = 'admin'
    WHERE id = (SELECT id FROM auth.users WHERE email = 'mastex.soporte@gmail.com');
  END IF;
END $$;

-- 2. Demo company (idempotent).
insert into public.companies (id, name, domain)
values ('11111111-1111-1111-1111-111111111111', 'EQUIZ Demo Co.', 'equiz.co')
on conflict (id) do nothing;

-- 3. Demo knowledge-base article (idempotent).
insert into public.knowledge_base (id, title, content, is_public, tags)
values (
  '22222222-2222-2222-2222-222222222222',
  'Cómo crear un ticket de soporte',
  'Ve al Dashboard, haz clic en "Crear Ticket", completa el título y la descripción, adjunta archivos si es necesario y envía.',
  true,
  array['soporte', 'tickets', 'guia']
)
on conflict (id) do nothing;
