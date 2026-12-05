-- ==============================================================================
-- ParQ Migration: Separate Tables for Car Parkings and Bike Parkings
-- Divides mixed parking registration into dedicated car_parkings & bike_parkings
-- ==============================================================================

-- 1. Table for Car Parkings Registration
create table if not exists public.car_parkings (
  id text primary key,
  -- Authority / Operator details
  name text not null,
  category text not null,
  description text not null default '',
  website text not null default '',
  contact text not null default '',
  designation text not null default '',
  phone text not null default '',
  alt_phone text not null default '',
  email text not null default '',
  preferred_contact text not null default '',
  address text not null default '',
  city text not null default 'Pune',
  locality text not null default '',
  state text not null default 'Maharashtra',
  pin text not null default '',
  verification text not null default 'Unverified',
  verified_on text not null default '',
  verify_notes text not null default '',
  permission_to_publish boolean not null default false,
  doc_ref text not null default '',
  doc_name text not null default '',
  added_on text not null default '',
  added_by text not null default '',
  notes text not null default '',
  active boolean not null default true,

  -- Parking location details
  p_name text not null default '',
  p_description text not null default '',
  p_category text not null default '',
  access text not null default '',
  p_address text not null default '',
  p_city text not null default 'Pune',
  p_locality text not null default '',
  lat text not null default '',
  lng text not null default '',
  landmark text not null default '',
  entrance_location text not null default '',
  directions text not null default '',

  -- Car-specific parking fields
  car_capacity text not null default '',
  suv_allowed boolean not null default true,
  max_height text not null default '',
  size_limits text not null default '',
  floors text not null default '',
  layout text not null default '',
  accessible_spaces text not null default '',
  reserved_spaces text not null default '',
  valet_available boolean not null default false,
  ev_car_charging boolean not null default false,
  ev_charging_spots text not null default '',

  -- Pricing
  price_type text not null default 'unspecified',
  models text[] not null default '{}',
  hourly_rate text not null default '',
  daily_rate text not null default '',
  monthly_rate text not null default '',
  free_duration text not null default '',
  extra_charges text not null default '',
  payments text[] not null default '{}',
  price_confirmed boolean not null default false,
  price_notes text not null default '',

  -- Operating hours & rules
  open text not null default '',
  close text not null default '',
  open24 boolean not null default false,
  days text[] not null default '{}',
  overnight text not null default 'unspecified',
  entry_restrictions text not null default '',
  holiday_timings text not null default '',
  facilities text[] not null default '{}',
  other_facilities text not null default '',
  entry_exit text not null default '',
  rules text not null default '',
  max_duration text not null default '',
  overnight_restrictions text not null default '',
  security_instructions text not null default '',
  prohibited text not null default '',
  disclaimer text not null default '',

  -- Media & Status
  cover_id text not null default '',
  featured_video_id text not null default '',
  listing_verified boolean not null default false,
  listing_verified_on text not null default '',
  show_contact_publicly boolean not null default false,
  status text not null default 'Draft',
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

-- 2. Prices & Media for Car Parkings
create table if not exists public.car_parking_prices (
  id text not null,
  parking_id text not null references public.car_parkings(id) on delete cascade,
  vehicle text not null default 'Cars',
  period text not null default 'Per hour',
  amount text not null default '',
  sort_order integer not null default 0,
  primary key (parking_id, id)
);

create table if not exists public.car_parking_media (
  id text not null,
  parking_id text not null references public.car_parkings(id) on delete cascade,
  media_type text not null check (media_type in ('image', 'video')),
  src text not null,
  category text not null default '',
  caption text not null default '',
  title text not null default '',
  description text not null default '',
  file_name text not null default '',
  file_size bigint not null default 0,
  duration numeric not null default 0,
  thumb text not null default '',
  sort_order integer not null default 0,
  primary key (parking_id, id)
);

-- 3. Table for Bike Parkings Registration
create table if not exists public.bike_parkings (
  id text primary key,
  -- Authority / Operator details
  name text not null,
  category text not null,
  description text not null default '',
  website text not null default '',
  contact text not null default '',
  designation text not null default '',
  phone text not null default '',
  alt_phone text not null default '',
  email text not null default '',
  preferred_contact text not null default '',
  address text not null default '',
  city text not null default 'Pune',
  locality text not null default '',
  state text not null default 'Maharashtra',
  pin text not null default '',
  verification text not null default 'Unverified',
  verified_on text not null default '',
  verify_notes text not null default '',
  permission_to_publish boolean not null default false,
  doc_ref text not null default '',
  doc_name text not null default '',
  added_on text not null default '',
  added_by text not null default '',
  notes text not null default '',
  active boolean not null default true,

  -- Parking location details
  p_name text not null default '',
  p_description text not null default '',
  p_category text not null default '',
  access text not null default '',
  p_address text not null default '',
  p_city text not null default 'Pune',
  p_locality text not null default '',
  lat text not null default '',
  lng text not null default '',
  landmark text not null default '',
  entrance_location text not null default '',
  directions text not null default '',

  -- Bike-specific parking fields
  bike_capacity text not null default '',
  helmet_storage boolean not null default false,
  helmet_locker_count text not null default '',
  dedicated_bike_bay boolean not null default true,
  covered_shed boolean not null default false,
  ev_bike_charging boolean not null default false,
  ev_bike_spots text not null default '',
  floors text not null default '',
  layout text not null default '',
  accessible_spaces text not null default '',
  reserved_spaces text not null default '',

  -- Pricing
  price_type text not null default 'unspecified',
  models text[] not null default '{}',
  hourly_rate text not null default '',
  daily_rate text not null default '',
  monthly_rate text not null default '',
  free_duration text not null default '',
  extra_charges text not null default '',
  payments text[] not null default '{}',
  price_confirmed boolean not null default false,
  price_notes text not null default '',

  -- Operating hours & rules
  open text not null default '',
  close text not null default '',
  open24 boolean not null default false,
  days text[] not null default '{}',
  overnight text not null default 'unspecified',
  entry_restrictions text not null default '',
  holiday_timings text not null default '',
  facilities text[] not null default '{}',
  other_facilities text not null default '',
  entry_exit text not null default '',
  rules text not null default '',
  max_duration text not null default '',
  overnight_restrictions text not null default '',
  security_instructions text not null default '',
  prohibited text not null default '',
  disclaimer text not null default '',

  -- Media & Status
  cover_id text not null default '',
  featured_video_id text not null default '',
  listing_verified boolean not null default false,
  listing_verified_on text not null default '',
  show_contact_publicly boolean not null default false,
  status text not null default 'Draft',
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

-- 4. Prices & Media for Bike Parkings
create table if not exists public.bike_parking_prices (
  id text not null,
  parking_id text not null references public.bike_parkings(id) on delete cascade,
  vehicle text not null default 'Two-wheelers',
  period text not null default 'Per hour',
  amount text not null default '',
  sort_order integer not null default 0,
  primary key (parking_id, id)
);

create table if not exists public.bike_parking_media (
  id text not null,
  parking_id text not null references public.bike_parkings(id) on delete cascade,
  media_type text not null check (media_type in ('image', 'video')),
  src text not null,
  category text not null default '',
  caption text not null default '',
  title text not null default '',
  description text not null default '',
  file_name text not null default '',
  file_size bigint not null default 0,
  duration numeric not null default 0,
  thumb text not null default '',
  sort_order integer not null default 0,
  primary key (parking_id, id)
);

-- 5. RLS Security Configuration
alter table public.car_parkings enable row level security;
alter table public.car_parking_prices enable row level security;
alter table public.car_parking_media enable row level security;

alter table public.bike_parkings enable row level security;
alter table public.bike_parking_prices enable row level security;
alter table public.bike_parking_media enable row level security;

-- Public read access policies
drop policy if exists "Public read car parkings" on public.car_parkings;
create policy "Public read car parkings" on public.car_parkings for select using (true);

drop policy if exists "Public read car parking prices" on public.car_parking_prices;
create policy "Public read car parking prices" on public.car_parking_prices for select using (true);

drop policy if exists "Public read car parking media" on public.car_parking_media;
create policy "Public read car parking media" on public.car_parking_media for select using (true);

drop policy if exists "Public read bike parkings" on public.bike_parkings;
create policy "Public read bike parkings" on public.bike_parkings for select using (true);

drop policy if exists "Public read bike parking prices" on public.bike_parking_prices;
create policy "Public read bike parking prices" on public.bike_parking_prices for select using (true);

drop policy if exists "Public read bike parking media" on public.bike_parking_media;
create policy "Public read bike parking media" on public.bike_parking_media for select using (true);

-- Authenticated / Admin full access policies
drop policy if exists "Admin manage car parkings" on public.car_parkings;
create policy "Admin manage car parkings" on public.car_parkings for all using (true) with check (true);

drop policy if exists "Admin manage car parking prices" on public.car_parking_prices;
create policy "Admin manage car parking prices" on public.car_parking_prices for all using (true) with check (true);

drop policy if exists "Admin manage car parking media" on public.car_parking_media;
create policy "Admin manage car parking media" on public.car_parking_media for all using (true) with check (true);

drop policy if exists "Admin manage bike parkings" on public.bike_parkings;
create policy "Admin manage bike parkings" on public.bike_parkings for all using (true) with check (true);

drop policy if exists "Admin manage bike parking prices" on public.bike_parking_prices;
create policy "Admin manage bike parking prices" on public.bike_parking_prices for all using (true) with check (true);

drop policy if exists "Admin manage bike parking media" on public.bike_parking_media;
create policy "Admin manage bike parking media" on public.bike_parking_media for all using (true) with check (true);

-- 6. Migrate existing authorities into car_parkings & bike_parkings
-- Migrate to car_parkings where car capacity or car vehicle is supported
insert into public.car_parkings (
  id, name, category, description, website, contact, designation, phone, alt_phone, email, preferred_contact,
  address, city, locality, state, pin, verification, verified_on, verify_notes, permission_to_publish, doc_ref, doc_name,
  added_on, added_by, notes, active, p_name, p_description, p_category, access, p_address, p_city, p_locality,
  lat, lng, landmark, entrance_location, directions, car_capacity, suv_allowed, max_height, size_limits, floors, layout,
  accessible_spaces, reserved_spaces, valet_available, ev_car_charging, ev_charging_spots, price_type, models, hourly_rate, daily_rate,
  free_duration, extra_charges, payments, price_confirmed, price_notes, open, close, open24, days, overnight,
  entry_restrictions, holiday_timings, facilities, other_facilities, entry_exit, rules, max_duration, overnight_restrictions,
  security_instructions, prohibited, disclaimer, cover_id, featured_video_id, listing_verified, listing_verified_on,
  show_contact_publicly, status
)
select
  'car_' || id, name, category, description, website, contact, designation, phone, alt_phone, email, preferred_contact,
  address, city, locality, state, pin, verification, verified_on, verify_notes, permission_to_publish, doc_ref, doc_name,
  added_on, added_by, notes, active,
  case when p_name like '%Two-Wheeler%' then replace(p_name, 'Two-Wheeler Plaza', 'Car Zone') else p_name end,
  p_description, p_category, access, p_address, p_city, p_locality, lat, lng, landmark, entrance_location, directions,
  coalesce(nullif(cap_car, ''), '50'), true, max_height, size_limits, floors, layout, accessible_spaces, reserved_spaces,
  false, 'EV charging' = any(facilities), '', price_type, models, '30', '250', free_duration, extra_charges, payments,
  price_confirmed, price_notes, open, close, open24, days, overnight, entry_restrictions, holiday_timings,
  facilities, other_facilities, entry_exit, rules, max_duration, overnight_restrictions, security_instructions, prohibited,
  disclaimer, cover_id, featured_video_id, listing_verified, listing_verified_on, show_contact_publicly, status
from public.authorities
where coalesce(nullif(cap_car, ''), '0')::integer > 0 or 'Cars' = any(vehicles) or 'SUVs' = any(vehicles)
on conflict (id) do nothing;

-- Migrate to bike_parkings where bike capacity or 2-wheeler vehicle is supported
insert into public.bike_parkings (
  id, name, category, description, website, contact, designation, phone, alt_phone, email, preferred_contact,
  address, city, locality, state, pin, verification, verified_on, verify_notes, permission_to_publish, doc_ref, doc_name,
  added_on, added_by, notes, active, p_name, p_description, p_category, access, p_address, p_city, p_locality,
  lat, lng, landmark, entrance_location, directions, bike_capacity, helmet_storage, helmet_locker_count, dedicated_bike_bay,
  covered_shed, ev_bike_charging, ev_bike_spots, floors, layout, accessible_spaces, reserved_spaces, price_type, models,
  hourly_rate, daily_rate, free_duration, extra_charges, payments, price_confirmed, price_notes, open, close, open24, days,
  overnight, entry_restrictions, holiday_timings, facilities, other_facilities, entry_exit, rules, max_duration,
  overnight_restrictions, security_instructions, prohibited, disclaimer, cover_id, featured_video_id, listing_verified,
  listing_verified_on, show_contact_publicly, status
)
select
  'bike_' || id, name, category, description, website, contact, designation, phone, alt_phone, email, preferred_contact,
  address, city, locality, state, pin, verification, verified_on, verify_notes, permission_to_publish, doc_ref, doc_name,
  added_on, added_by, notes, active,
  case when p_name not like '%Two-Wheeler%' and p_name not like '%Bike%' then p_name || ' (2W Bay)' else p_name end,
  p_description, p_category, access, p_address, p_city, p_locality, lat, lng, landmark, entrance_location, directions,
  coalesce(nullif(cap2w, ''), '100'), true, '20', true, 'Covered parking' = any(facilities),
  'Two-wheeler EV charging' = any(facilities) or 'EV charging' = any(facilities), '', floors, layout, accessible_spaces,
  reserved_spaces, price_type, models, '10', '50', free_duration, extra_charges, payments, price_confirmed, price_notes,
  open, close, open24, days, overnight, entry_restrictions, holiday_timings, facilities, other_facilities, entry_exit, rules,
  max_duration, overnight_restrictions, security_instructions, prohibited, disclaimer, cover_id, featured_video_id,
  listing_verified, listing_verified_on, show_contact_publicly, status
from public.authorities
where coalesce(nullif(cap2w, ''), '0')::integer > 0 or 'Two-wheelers' = any(vehicles)
on conflict (id) do nothing;

-- Migrate media and prices for car parkings
insert into public.car_parking_prices (id, parking_id, vehicle, period, amount, sort_order)
select 'pr_' || ap.id, 'car_' || ap.authority_id, ap.vehicle, ap.period, ap.amount, ap.sort_order
from public.authority_prices ap
join public.car_parkings cp on cp.id = 'car_' || ap.authority_id
where ap.vehicle != 'Two-wheelers'
on conflict (parking_id, id) do nothing;

insert into public.car_parking_media (id, parking_id, media_type, src, category, caption, title, description, file_name, file_size, duration, thumb, sort_order)
select 'm_' || am.id, 'car_' || am.authority_id, am.media_type, am.src, am.category, am.caption, am.title, am.description, am.file_name, am.file_size, am.duration, am.thumb, am.sort_order
from public.authority_media am
join public.car_parkings cp on cp.id = 'car_' || am.authority_id
on conflict (parking_id, id) do nothing;

-- Migrate media and prices for bike parkings
insert into public.bike_parking_prices (id, parking_id, vehicle, period, amount, sort_order)
select 'pr_' || ap.id, 'bike_' || ap.authority_id, ap.vehicle, ap.period, ap.amount, ap.sort_order
from public.authority_prices ap
join public.bike_parkings bp on bp.id = 'bike_' || ap.authority_id
where ap.vehicle = 'Two-wheelers' or ap.vehicle = 'Motorcycle' or ap.vehicle = 'Scooter'
on conflict (parking_id, id) do nothing;

insert into public.bike_parking_media (id, parking_id, media_type, src, category, caption, title, description, file_name, file_size, duration, thumb, sort_order)
select 'm_' || am.id, 'bike_' || am.authority_id, am.media_type, am.src, am.category, am.caption, am.title, am.description, am.file_name, am.file_size, am.duration, am.thumb, am.sort_order
from public.authority_media am
join public.bike_parkings bp on bp.id = 'bike_' || am.authority_id
on conflict (parking_id, id) do nothing;

