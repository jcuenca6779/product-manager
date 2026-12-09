-- Ejecutar en SQL Editor de un proyecto Supabase dedicado a esta actividad.
create table public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) > 0),
  description text not null check (length(trim(description)) > 0),
  price numeric not null check (price > 0 and price < 'Infinity'::numeric),
  stock integer not null check (stock >= 0),
  category text not null check (length(trim(category)) > 0),
  user_id uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;

-- Permisos mínimos: usuarios autenticados solo pueden insertar.
revoke all on table public.products from anon, authenticated;
grant usage on schema public to authenticated;
grant insert on table public.products to authenticated;

create policy "Insertar productos propios"
on public.products
for insert
to authenticated
with check ((select auth.uid()) = user_id);
