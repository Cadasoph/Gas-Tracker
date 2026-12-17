-- Run this in Supabase Dashboard > SQL Editor before using vehicle sync.
-- Vehicle photos remain on the device; only the vehicle details are stored here.
create table if not exists public.vehicles (
    vehicle_id uuid primary key,
    user_id uuid not null references auth.users(id) on delete cascade,
    make text not null,
    model text not null,
    year integer not null,
    fuel_type text not null check (fuel_type in ('regular', 'premium', 'diesel')),
    tank_size_gallons double precision not null,
    mpg double precision not null,
    vehicle_class text,
    epa_vehicle_id text,
    is_active boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- Upgrade an existing vehicles table too. The app upserts on vehicle_id;
-- add and backfill it without removing any existing columns or records.
alter table public.vehicles
    add column if not exists vehicle_id uuid;

update public.vehicles
set vehicle_id = gen_random_uuid()
where vehicle_id is null;

alter table public.vehicles
    alter column vehicle_id set default gen_random_uuid(),
    alter column vehicle_id set not null;

create unique index if not exists vehicles_vehicle_id_uidx
    on public.vehicles (vehicle_id);

alter table public.vehicles enable row level security;

drop policy if exists "Users can view their own vehicles" on public.vehicles;
create policy "Users can view their own vehicles"
    on public.vehicles for select to authenticated
    using ((select auth.uid()) = user_id);

drop policy if exists "Users can add their own vehicles" on public.vehicles;
create policy "Users can add their own vehicles"
    on public.vehicles for insert to authenticated
    with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own vehicles" on public.vehicles;
create policy "Users can update their own vehicles"
    on public.vehicles for update to authenticated
    using ((select auth.uid()) = user_id)
    with check ((select auth.uid()) = user_id);

create or replace function public.set_vehicle_updated_at()
returns trigger
language plpgsql
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

drop trigger if exists set_vehicles_updated_at on public.vehicles;
create trigger set_vehicles_updated_at
    before update on public.vehicles
    for each row execute function public.set_vehicle_updated_at();

-- Make the new column visible to the Supabase REST API immediately.
notify pgrst, 'reload schema';
