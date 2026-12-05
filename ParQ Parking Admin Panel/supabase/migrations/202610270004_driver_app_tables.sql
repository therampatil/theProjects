-- ==============================================================================
-- Tables for Driver Mobile Application (Profiles, Vehicles, Saved Parkings, Notifications)
-- Compatible with ParQ Parking Admin Panel Supabase Project
-- ==============================================================================

-- 1. Profiles Table for Drivers
create table if not exists public.profiles (
    id uuid primary key references auth.users(id) on delete cascade,
    email text unique not null,
    full_name text not null default 'Driver',
    phone_number text,
    role text not null default 'driver',
    avatar_url text,
    created_at timestamptz not null default timezone('utc'::text, now()),
    updated_at timestamptz not null default timezone('utc'::text, now())
);

-- Trigger: Automatically populate public.profiles when user signs up
create or replace function public.handle_new_driver_user()
returns trigger as $$
begin
    insert into public.profiles (id, email, full_name, role)
    values (
        new.id,
        coalesce(new.email, ''),
        coalesce(new.raw_user_meta_data->>'full_name', 'Driver'),
        coalesce(new.raw_user_meta_data->>'role', 'driver')
    )
    on conflict (id) do update
    set
        email = excluded.email,
        full_name = coalesce(excluded.full_name, public.profiles.full_name),
        updated_at = timezone('utc'::text, now());
    return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_driver_user_created on auth.users;
create trigger on_driver_user_created
    after insert on auth.users
    for each row execute procedure public.handle_new_driver_user();

-- Backfill any existing auth.users into profiles
insert into public.profiles (id, email, full_name, role)
select 
    id, 
    coalesce(email, ''), 
    coalesce(raw_user_meta_data->>'full_name', 'Driver'), 
    coalesce(raw_user_meta_data->>'role', 'driver')
from auth.users
on conflict (id) do nothing;

-- 2. Vehicles Table
create table if not exists public.vehicles (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles(id) on delete cascade,
    license_plate text not null,
    brand text not null,
    model text not null,
    vehicle_type text not null default 'Car',
    is_default boolean not null default true,
    created_at timestamptz not null default timezone('utc'::text, now()),
    updated_at timestamptz not null default timezone('utc'::text, now())
);

create index if not exists idx_vehicles_user_id on public.vehicles(user_id);

-- 3. Saved Parkings Table (Linked to Authorities / Parking Spots)
create table if not exists public.saved_parkings (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles(id) on delete cascade,
    spot_id text not null,
    created_at timestamptz not null default timezone('utc'::text, now()),
    unique(user_id, spot_id)
);

create index if not exists idx_saved_parkings_user_id on public.saved_parkings(user_id);

-- 4. Notifications Table
create table if not exists public.notifications (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles(id) on delete cascade,
    title text not null,
    message text not null,
    type text not null default 'general',
    is_read boolean not null default false,
    created_at timestamptz not null default timezone('utc'::text, now())
);

create index if not exists idx_notifications_user_id on public.notifications(user_id);

-- RLS Configuration
alter table public.profiles enable row level security;
alter table public.vehicles enable row level security;
alter table public.saved_parkings enable row level security;
alter table public.notifications enable row level security;

-- Profiles Policies
drop policy if exists "Drivers can view their own profile" on public.profiles;
create policy "Drivers can view their own profile"
    on public.profiles for select
    to authenticated
    using (auth.uid() = id);

drop policy if exists "Drivers can update their own profile" on public.profiles;
create policy "Drivers can update their own profile"
    on public.profiles for update
    to authenticated
    using (auth.uid() = id);

-- Vehicles Policies
drop policy if exists "Drivers can view their own vehicles" on public.vehicles;
create policy "Drivers can view their own vehicles"
    on public.vehicles for select
    to authenticated
    using (auth.uid() = user_id);

drop policy if exists "Drivers can manage their own vehicles" on public.vehicles;
create policy "Drivers can manage their own vehicles"
    on public.vehicles for all
    to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

-- Saved Parkings Policies
drop policy if exists "Drivers can view their saved parkings" on public.saved_parkings;
create policy "Drivers can view their saved parkings"
    on public.saved_parkings for select
    to authenticated
    using (auth.uid() = user_id);

drop policy if exists "Drivers can manage their saved parkings" on public.saved_parkings;
create policy "Drivers can manage their saved parkings"
    on public.saved_parkings for all
    to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

-- Notifications Policies
drop policy if exists "Drivers can view their own notifications" on public.notifications;
create policy "Drivers can view their own notifications"
    on public.notifications for select
    to authenticated
    using (auth.uid() = user_id);

drop policy if exists "Drivers can update their own notifications" on public.notifications;
create policy "Drivers can update their own notifications"
    on public.notifications for update
    to authenticated
    using (auth.uid() = user_id);
