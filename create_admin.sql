-- Activar la extensión para encriptar contraseñas (si no está activa)
create extension if not exists "pgcrypto";

DO $$
DECLARE
  new_user_id uuid := uuid_generate_v4();
BEGIN
  -- Verificar si el usuario ya existe
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE email = 'mastex.soporte@gmail.com') THEN
    
    -- Insertar en auth.users
    INSERT INTO auth.users (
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
