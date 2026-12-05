-- ==============================================================================
-- ParQ Migration: 2-Wheeler Parking Compatibility & Fleet Enhancements
-- Adds explicit two-wheeler support to driver app vehicle profiles & parkings
-- ==============================================================================

-- 1. Ensure public.vehicles table defaults and allows Two-wheeler / Bike / Scooter types
alter table if exists public.vehicles
    alter column vehicle_type set default 'Two-wheeler';

comment on column public.vehicles.vehicle_type is 'Type of vehicle: Two-wheeler, Motorcycle, Scooter, Car, SUV, EV';

-- 2. Index for filtering vehicles by vehicle_type
create index if not exists idx_vehicles_type on public.vehicles(vehicle_type);

-- 3. Helpful view for fast aggregation of parking capacity by vehicle type
create or replace view public.parking_capacity_summary as
select
    id as authority_id,
    p_name,
    p_locality,
    p_city,
    status,
    'Two-wheelers' = any(vehicles) as accepts_2w,
    'Cars' = any(vehicles) or 'SUVs' = any(vehicles) as accepts_car,
    nullif(cap2w, '')::integer as cap_2w,
    nullif(cap_car, '')::integer as cap_car,
    nullif(cap_total, '')::integer as cap_total,
    price_type,
    updated_at
from public.authorities;

comment on view public.parking_capacity_summary is 'Summary view of 2-wheeler and 4-wheeler parking capacity across ParQ';

-- 4. Seed dedicated Two-Wheeler Authority into database: JM Road Municipal Two-Wheeler Plaza
insert into public.authorities (
  id, name, category, description, website, contact, designation, phone, email,
  address, city, locality, state, pin, verification, verified_on, permission_to_publish,
  added_on, added_by, notes, active,
  p_name, p_description, p_category, access,
  p_address, p_city, p_locality, lat, lng, landmark, entrance_location, directions,
  vehicles, max_height, cap_total, cap2w, cap_car, floors, layout, accessible_spaces, reserved_spaces,
  price_type, models, free_duration, extra_charges, payments, price_confirmed, price_notes,
  open, close, open24, days, overnight, entry_restrictions, holiday_timings, facilities, rules,
  cover_id, listing_verified, listing_verified_on, show_contact_publicly, status
) values (
  'auth_jm_road_2w',
  'JM Road Two-Wheeler Parking Authority (PMC)',
  'Public parking operator',
  'PMC dedicated multi-tier two-wheeler parking plaza with helmet storage and fast EV bike charging on Jangali Maharaj Road.',
  'https://pmc.gov.in/parking/jm-road',
  'Sachin Patil',
  'Chief Parking Inspector',
  '+91 20 2550 4422',
  'jmroad.parking@pmc.gov.in',
  'JM Road, near Sambhaji Park, Shivajinagar',
  'Pune',
  'Shivajinagar',
  'Maharashtra',
  '411005',
  'Verified',
  '2026-10-28',
  true,
  '2026-10-28',
  'ParQ Admin',
  'Dedicated 2-wheeler zone established to decongest Deccan Gymkhana.',
  true,
  'JM Road Municipal Two-Wheeler Plaza',
  'Dedicated covered two-wheeler parking facility featuring 300+ marked bike bays, security guards, helmet locker stalls, and electric two-wheeler charging points.',
  'Covered parking',
  'Public parking',
  'Opposite Chhatrapati Sambhaji Garden, JM Road, Shivajinagar, Pune 411005',
  'Pune',
  'Shivajinagar',
  '18.5255',
  '73.8488',
  'Opposite Sambhaji Park main entrance',
  'Entrance ramp from JM Road main corridor',
  'Enter via the dedicated two-wheeler lane on the left immediately after Sambhaji Park gate.',
  array['Two-wheelers', 'Electric vehicles', 'Cars'],
  '2.4 m',
  '350',
  '300',
  '50',
  '2',
  'Covered',
  '10',
  '15',
  'paid',
  array['Per hour', 'Per day'],
  '15 minutes drop-off window',
  'Overnight parking ₹50; Lost token ₹50',
  array['UPI', 'FASTag', 'Cash'],
  true,
  'Regulated by Pune Municipal Corporation (PMC) two-wheeler parking schedule.',
  '06:00',
  '23:30',
  false,
  array['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  'yes',
  'Last entry 23:00',
  'Open on all public holidays',
  array['Covered parking', 'CCTV surveillance', 'Security personnel', 'Lighting', 'Dedicated two-wheeler bay', 'Helmet storage / locker', 'Two-wheeler EV charging', 'Barrier-controlled entry', 'Digital payment'],
  'Park within marked 2-wheeler bays. Lock helmet in designated lockers. Keep ticket safe.',
  'img_jm_01',
  true,
  '2026-10-28',
  true,
  'Published'
)
on conflict (id) do update set
  name = excluded.name,
  p_name = excluded.p_name,
  p_address = excluded.p_address,
  vehicles = excluded.vehicles,
  cap_total = excluded.cap_total,
  cap2w = excluded.cap2w,
  cap_car = excluded.cap_car,
  price_type = excluded.price_type,
  facilities = excluded.facilities,
  status = excluded.status,
  updated_at = now();

-- Seed prices for JM Road Two-Wheeler Plaza
insert into public.authority_prices (id, authority_id, vehicle, period, amount, sort_order)
values
  ('pr_jm_01', 'auth_jm_road_2w', 'Two-wheelers', 'Per hour', '5', 0),
  ('pr_jm_02', 'auth_jm_road_2w', 'Two-wheelers', 'Per day', '40', 1),
  ('pr_jm_03', 'auth_jm_road_2w', 'Cars', 'Per hour', '20', 2),
  ('pr_jm_04', 'auth_jm_road_2w', 'Cars', 'Per day', '150', 3)
on conflict (authority_id, id) do update set
  vehicle = excluded.vehicle,
  period = excluded.period,
  amount = excluded.amount,
  sort_order = excluded.sort_order;

-- Seed media for JM Road Two-Wheeler Plaza
insert into public.authority_media (id, authority_id, media_type, src, category, caption, file_name, file_size, sort_order)
values
  ('img_jm_01', 'auth_jm_road_2w', 'image', 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=900&h=600&fit=crop&auto=format', 'Main parking entrance', 'Entrance gate with dedicated two-wheeler bays and boom barrier', 'jm_entrance.jpg', 345000, 0),
  ('img_jm_02', 'auth_jm_road_2w', 'image', 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=900&h=600&fit=crop&auto=format', 'Interior parking area', 'Covered two-wheeler bays and EV bike charging station', 'jm_bays.jpg', 420000, 1)
on conflict (authority_id, id) do update set
  src = excluded.src,
  caption = excluded.caption;
