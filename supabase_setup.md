# Guía de Configuración de Supabase

Sigue estos pasos para configurar tu proyecto en Supabase y conectar la aplicación.

## 1. Crear Cuenta y Proyecto
1.  Ve a [https://supabase.com/](https://supabase.com/) y regístrate o inicia sesión.
2.  Haz clic en **"New Project"**.
3.  Selecciona tu organización.
4.  Ingresa un **Nombre** (ej. `support-ticket-app`) y una **Contraseña** segura para la base de datos.
5.  Selecciona una **Región** cercana a ti.
6.  Haz clic en **"Create new project"**.

## 2. Obtener Credenciales
Una vez creado el proyecto (puede tardar unos minutos):
1.  Ve a **Settings** (icono de engranaje en la barra lateral) -> **API**.
2.  Copia la **Project URL**.
3.  Copia la **anon public** key.

Estas son las credenciales que necesitas enviarme o colocar en el archivo `.env.local`.

## 3. Configurar la Base de Datos
1.  En el panel de Supabase, ve al **SQL Editor** (icono de terminal en la barra lateral).
2.  Haz clic en **"New query"**.
3.  Copia y pega el siguiente código SQL (contenido de `supabase/schema.sql`):

```sql
-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- Create Enum Types
create type user_role as enum ('admin', 'client');
create type ticket_status as enum ('open', 'in_progress', 'resolved', 'closed');
create type ticket_priority as enum ('low', 'medium', 'high', 'critical');

-- COMPANIES Table
create table companies (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  domain text, -- for auto-assignment based on email
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- PROFILES Table (Extends auth.users)
create table profiles (
  id uuid references auth.users on delete cascade primary key,
  full_name text,
  role user_role default 'client',
  company_id uuid references companies(id),
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- TICKETS Table
create table tickets (
  id uuid primary key default uuid_generate_v4(),
  consecutive_id serial, -- Auto-incrementing ID for display
  title text not null,
  description text,
  status ticket_status default 'open',
  priority ticket_priority default 'medium',
  company_id uuid references companies(id) not null,
  assigned_to uuid references profiles(id), -- Admin assigned
  created_by uuid references auth.users(id) not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- TICKET MESSAGES Table
create table ticket_messages (
  id uuid primary key default uuid_generate_v4(),
  ticket_id uuid references tickets(id) on delete cascade not null,
  user_id uuid references auth.users(id) not null,
  message text not null,
  is_internal boolean default false, -- For admin-only notes
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- KNOWLEDGE BASE Table
create table knowledge_base (
  id uuid primary key default uuid_generate_v4(),
  title text not null,
  content text not null,
  is_public boolean default true, -- Visible to clients?
  tags text[],
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- ROW LEVEL SECURITY (RLS) POLICIES

-- Enable RLS
alter table profiles enable row level security;
alter table companies enable row level security;
alter table tickets enable row level security;
alter table ticket_messages enable row level security;
alter table knowledge_base enable row level security;

-- PROFILES Policies
create policy "Public profiles are viewable by everyone" on profiles
  for select using (true);

create policy "Users can insert their own profile" on profiles
  for insert with check (auth.uid() = id);

create policy "Users can update own profile" on profiles
  for update using (auth.uid() = id);

-- TICKETS Policies

-- Admins can see all tickets
create policy "Admins view all tickets" on tickets
  for select using (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid() and profiles.role = 'admin'
    )
  );

-- Clients can only see their company's tickets
create policy "Clients view company tickets" on tickets
  for select using (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid() 
      and profiles.role = 'client'
      and profiles.company_id = tickets.company_id
    )
  );

-- Clients can create tickets (automatically assigned to their company)
create policy "Clients create tickets" on tickets
  for insert with check (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid() 
      and profiles.role = 'client'
      and profiles.company_id = company_id
    )
  );

-- Admins can update tickets
create policy "Admins update tickets" on tickets
  for update using (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid() and profiles.role = 'admin'
    )
  );

-- FUNCTIONS & TRIGGERS

-- Handle new user signup (Trigger)
create or replace function public.handle_new_user() 
returns trigger as $$
begin
  insert into public.profiles (id, full_name, role)
  values (new.id, new.raw_user_meta_data->>'full_name', 'client');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
```

4.  Haz clic en **"Run"** para ejecutar el script y crear las tablas.

## 4. Crear un Usuario de Prueba (Opcional pero recomendado)
1.  Ve a **Authentication** -> **Users**.
2.  Haz clic en **"Add User"** -> **"Create New User"**.
3.  Ingresa un email y contraseña.
4.  (Importante) Para que funcione el sistema de roles, deberás asignar manualmente el rol de 'admin' o 'client' en la tabla `profiles` si el trigger no lo hace como esperas, o para crear tu primer admin.
    *   Ve a **Table Editor** -> **profiles**.
    *   Busca tu usuario y cambia el campo `role` a `admin`.
