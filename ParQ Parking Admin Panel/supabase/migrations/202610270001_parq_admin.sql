-- ParQ Admin MVP relational schema.
-- The first user created in Supabase Auth is activated as the sole admin.
create table if not exists public.admin_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default 'ParQ Administrator',
  role text not null default 'admin' check (role = 'admin'),
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.create_parq_admin_profile()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.admin_profiles (user_id, full_name, is_active)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', 'ParQ Administrator'),
    not exists (select 1 from public.admin_profiles where is_active)
  );
  return new;
end;
$$;

drop trigger if exists on_parq_admin_created on auth.users;
create trigger on_parq_admin_created
  after insert on auth.users
  for each row execute procedure public.create_parq_admin_profile();

create unique index if not exists one_active_parq_admin
  on public.admin_profiles ((is_active))
  where is_active;

-- Also supports projects where the Auth user was created before this migration.
insert into public.admin_profiles (user_id, full_name, is_active)
select
  id,
  coalesce(raw_user_meta_data ->> 'full_name', 'ParQ Administrator'),
  true
from auth.users
where not exists (select 1 from public.admin_profiles)
order by created_at
limit 1
on conflict (user_id) do nothing;

create table if not exists public.authorities (
  id text primary key,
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
  city text not null default '',
  locality text not null default '',
  state text not null default '',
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
  p_name text not null default '',
  p_description text not null default '',
  p_category text not null default '',
  access text not null default '',
  p_address text not null default '',
  p_city text not null default '',
  p_locality text not null default '',
  lat text not null default '',
  lng text not null default '',
  landmark text not null default '',
  entrance_location text not null default '',
  directions text not null default '',
  vehicles text[] not null default '{}',
  other_vehicle text not null default '',
  max_height text not null default '',
  size_limits text not null default '',
  access_conditions text not null default '',
  cap_total text not null default '',
  cap2w text not null default '',
  cap_car text not null default '',
  floors text not null default '',
  layout text not null default '',
  accessible_spaces text not null default '',
  reserved_spaces text not null default '',
  price_type text not null default 'unspecified',
  models text[] not null default '{}',
  free_duration text not null default '',
  extra_charges text not null default '',
  payments text[] not null default '{}',
  price_confirmed boolean not null default false,
  price_notes text not null default '',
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
  cover_id text not null default '',
  featured_video_id text not null default '',
  listing_verified boolean not null default false,
  listing_verified_on text not null default '',
  show_contact_publicly boolean not null default false,
  status text not null default 'Draft',
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists public.authority_prices (
  id text not null,
  authority_id text not null references public.authorities(id) on delete cascade,
  vehicle text not null default '',
  period text not null default '',
  amount text not null default '',
  sort_order integer not null default 0,
  primary key (authority_id, id)
);

create table if not exists public.authority_media (
  id text not null,
  authority_id text not null references public.authorities(id) on delete cascade,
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
  primary key (authority_id, id)
);

create table if not exists public.activity_log (
  id text primary key,
  actor_id uuid not null references auth.users(id),
  authority_id text references public.authorities(id) on delete set null,
  text text not null,
  link text not null default '',
  occurred_at timestamptz not null default now()
);

create index if not exists authorities_updated_at_idx
  on public.authorities (updated_at desc);
create index if not exists activity_log_occurred_at_idx
  on public.activity_log (occurred_at desc);

alter table public.admin_profiles enable row level security;
alter table public.authorities enable row level security;
alter table public.authority_prices enable row level security;
alter table public.authority_media enable row level security;
alter table public.activity_log enable row level security;
