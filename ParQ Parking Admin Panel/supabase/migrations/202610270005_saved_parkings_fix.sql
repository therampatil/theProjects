-- Ensure saved_parkings has parking_spot_id column for driver app compatibility
alter table public.saved_parkings add column if not exists parking_spot_id text;

-- Sync parking_spot_id and spot_id if either is filled
update public.saved_parkings set parking_spot_id = spot_id where parking_spot_id is null;
update public.saved_parkings set spot_id = parking_spot_id where spot_id is null;
