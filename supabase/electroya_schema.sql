-- Electroya: almacenamiento privado por usuario
-- Ejecutar en Supabase > SQL Editor > New query.
create table if not exists public.electroya_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{"clients":[],"nextId":1,"capitalBase":0,"capitalMovements":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.electroya_data enable row level security;

drop policy if exists "Users can read own Electroya data" on public.electroya_data;
create policy "Users can read own Electroya data"
on public.electroya_data for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert own Electroya data" on public.electroya_data;
create policy "Users can insert own Electroya data"
on public.electroya_data for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update own Electroya data" on public.electroya_data;
create policy "Users can update own Electroya data"
on public.electroya_data for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

grant select, insert, update on public.electroya_data to authenticated;

-- Habilitar avisos en tiempo real para que otros teléfonos reciban cambios.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'electroya_data'
  ) then
    alter publication supabase_realtime add table public.electroya_data;
  end if;
end $$;
