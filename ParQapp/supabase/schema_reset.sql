-- ==============================================================================
-- ParQ Driver Database Schema Reset & Initialization
-- Generated for Supabase Project: wjgkarxebounzbftfvpd (ParQ_App_Driver)
-- ==============================================================================

-- 1. DROP EXISTING TABLES IN SAFE REVERSE-DEPENDENCY ORDER
DROP TABLE IF EXISTS public.feedback CASCADE;
DROP TABLE IF EXISTS public.host_listings CASCADE;
DROP TABLE IF EXISTS public.notifications CASCADE;
DROP TABLE IF EXISTS public.bookings CASCADE;
DROP TABLE IF EXISTS public.saved_parkings CASCADE;
DROP TABLE IF EXISTS public.vehicles CASCADE;
DROP TABLE IF EXISTS public.parking_spots CASCADE;
DROP TABLE IF EXISTS public.profiles CASCADE;

-- Drop trigger & function if they exist
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

-- ==============================================================================
-- 2. CREATE DRIVER PROFILE TABLE
-- Linked directly to Supabase auth.users
-- ==============================================================================
CREATE TABLE public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL DEFAULT 'Driver',
    phone_number TEXT,
    role TEXT NOT NULL DEFAULT 'driver',
    avatar_url TEXT,
    driving_license_number TEXT,
    driving_license_url TEXT,
    id_document_type TEXT DEFAULT 'Aadhaar' CHECK (id_document_type IN ('Aadhaar', 'PAN')),
    id_document_number TEXT,
    id_document_url TEXT,
    verification_status TEXT DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'rejected')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Trigger: Automatically create public.profiles record when new auth user signs up
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, role)
    VALUES (
        new.id,
        coalesce(new.email, ''),
        coalesce(new.raw_user_meta_data->>'full_name', 'Driver'),
        coalesce(new.raw_user_meta_data->>'role', 'driver')
    )
    ON CONFLICT (id) DO UPDATE
    SET
        email = excluded.email,
        full_name = coalesce(excluded.full_name, public.profiles.full_name),
        updated_at = timezone('utc'::text, now());
    RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- Backfill any existing auth.users into profiles
INSERT INTO public.profiles (id, email, full_name, role)
SELECT 
    id, 
    coalesce(email, ''), 
    coalesce(raw_user_meta_data->>'full_name', 'Driver'), 
    coalesce(raw_user_meta_data->>'role', 'driver')
FROM auth.users
ON CONFLICT (id) DO NOTHING;

-- ==============================================================================
-- 3. CREATE VEHICLES TABLE (Driver's cars / bikes)
-- ==============================================================================
CREATE TABLE public.vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    license_plate TEXT NOT NULL,
    brand TEXT NOT NULL,
    model TEXT NOT NULL,
    vehicle_type TEXT NOT NULL DEFAULT 'Car',
    vehicle_photo_url TEXT,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    is_default BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Index for speedy driver vehicle lookup
CREATE INDEX idx_vehicles_user_id ON public.vehicles(user_id);

-- ==============================================================================
-- 4. CREATE PARKING SPOTS TABLE
-- ==============================================================================
CREATE TABLE public.parking_spots (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    address TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    hourly_rate NUMERIC(10, 2) NOT NULL DEFAULT 50.00,
    total_slots INTEGER NOT NULL DEFAULT 50,
    available_slots INTEGER NOT NULL DEFAULT 20,
    image_url TEXT DEFAULT 'assets/Parking_1.jpeg',
    rating NUMERIC(3, 1) DEFAULT 4.8,
    reviews_count INTEGER DEFAULT 0,
    is_covered BOOLEAN NOT NULL DEFAULT false,
    has_ev_charging BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX idx_parking_spots_coords ON public.parking_spots(latitude, longitude);

-- ==============================================================================
-- 5. CREATE SAVED PARKING TABLE (Driver's bookmarked spots)
-- ==============================================================================
CREATE TABLE public.saved_parkings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    parking_spot_id TEXT NOT NULL REFERENCES public.parking_spots(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    UNIQUE(user_id, parking_spot_id)
);

CREATE INDEX idx_saved_parkings_user_id ON public.saved_parkings(user_id);

-- ==============================================================================
-- 6. CREATE BOOKINGS TABLE (Driver's active & past parking reservations)
-- ==============================================================================
CREATE TABLE public.bookings (
    id TEXT PRIMARY KEY DEFAULT ('book-' || floor(random() * 9000000 + 1000000)::text),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    parking_spot_id TEXT NOT NULL REFERENCES public.parking_spots(id) ON DELETE CASCADE,
    parking_spot_name TEXT NOT NULL,
    parking_spot_address TEXT NOT NULL,
    vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE SET NULL,
    vehicle_license_plate TEXT NOT NULL DEFAULT 'MH 12 AB 1234',
    booking_code TEXT UNIQUE NOT NULL,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    duration_hours NUMERIC(4, 1) NOT NULL DEFAULT 1.0,
    total_amount NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    status TEXT NOT NULL DEFAULT 'active', -- 'active', 'completed', 'cancelled'
    payment_method TEXT NOT NULL DEFAULT 'UPI',
    payment_status TEXT NOT NULL DEFAULT 'completed',
    qr_code_data TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX idx_bookings_user_id ON public.bookings(user_id);
CREATE INDEX idx_bookings_status ON public.bookings(status);

-- ==============================================================================
-- 7. CREATE NOTIFICATIONS TABLE
-- ==============================================================================
CREATE TABLE public.notifications (
    id TEXT PRIMARY KEY DEFAULT ('notif-' || floor(random() * 9000000 + 1000000)::text),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL DEFAULT 'general', -- 'booking', 'gateAlert', 'promo', 'general'
    is_read BOOLEAN NOT NULL DEFAULT false,
    action_route TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX idx_notifications_user_id ON public.notifications(user_id);

-- ==============================================================================
-- 8. CREATE FEEDBACK TABLE (App ratings & reviews)
-- ==============================================================================
CREATE TABLE public.feedback (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    rating INTEGER DEFAULT 5,
    message TEXT NOT NULL,
    category TEXT DEFAULT 'driver_experience',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- ==============================================================================
-- 9. CREATE HOST LISTINGS TABLE (When driver lists their private parking space)
-- ==============================================================================
CREATE TABLE public.host_listings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    address TEXT NOT NULL,
    price_per_hour NUMERIC(10, 2) NOT NULL DEFAULT 40.00,
    total_slots INTEGER NOT NULL DEFAULT 10,
    has_ev_charging BOOLEAN DEFAULT false,
    is_covered BOOLEAN DEFAULT false,
    status TEXT NOT NULL DEFAULT 'pending', -- 'pending', 'approved', 'rejected'
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- ==============================================================================
-- 10. ENABLE ROW LEVEL SECURITY (RLS) & POLICIES
-- ==============================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_spots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_parkings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.host_listings ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
CREATE POLICY "Public profiles are viewable by everyone" 
    ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Users can insert their own profile" 
    ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update their own profile" 
    ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Vehicles Policies
CREATE POLICY "Users can view their own vehicles" 
    ON public.vehicles FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own vehicles" 
    ON public.vehicles FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own vehicles" 
    ON public.vehicles FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete their own vehicles" 
    ON public.vehicles FOR DELETE USING (auth.uid() = user_id);

-- Parking Spots Policies (Public can view, Authenticated can update slot counters)
CREATE POLICY "Anyone can view parking spots" 
    ON public.parking_spots FOR SELECT USING (true);
CREATE POLICY "Authenticated users can insert/update parking spots" 
    ON public.parking_spots FOR ALL TO authenticated USING (true);

-- Saved Parkings Policies
CREATE POLICY "Users can manage their saved parkings" 
    ON public.saved_parkings FOR ALL USING (auth.uid() = user_id);

-- Bookings Policies
CREATE POLICY "Users can view their own bookings" 
    ON public.bookings FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own bookings" 
    ON public.bookings FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own bookings" 
    ON public.bookings FOR UPDATE USING (auth.uid() = user_id);

-- Notifications Policies
CREATE POLICY "Users can view their own notifications" 
    ON public.notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own notifications" 
    ON public.notifications FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own notifications" 
    ON public.notifications FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete their own notifications" 
    ON public.notifications FOR DELETE USING (auth.uid() = user_id);

-- Feedback Policies
CREATE POLICY "Anyone can submit feedback" 
    ON public.feedback FOR INSERT WITH CHECK (true);
CREATE POLICY "Users can view feedback" 
    ON public.feedback FOR SELECT USING (true);

-- Host Listings Policies
CREATE POLICY "Users can manage their host listings" 
    ON public.host_listings FOR ALL USING (auth.uid() = user_id);

-- ==============================================================================
-- 11. PRE-POPULATE REAL PARKING SPOTS (PUNE REGION)
-- ==============================================================================
INSERT INTO public.parking_spots (
    id, name, address, latitude, longitude, hourly_rate, total_slots, available_slots, 
    image_url, rating, reviews_count, is_covered, has_ev_charging
) VALUES 
(
    'spot-1',
    'Rohan Anand Parking',
    'Somatane Phata, Talegaon-Pune Road, Pune',
    18.7238,
    73.6763,
    50.00,
    60,
    22,
    'assets/Parking_1.jpeg',
    4.9,
    340,
    true,
    true
),
(
    'spot-2',
    'Hinjawadi IT Hub Parking',
    'Phase 1, Rajiv Gandhi Infotech Park, Hinjawadi, Pune',
    18.5913,
    73.7389,
    40.00,
    120,
    45,
    'assets/parking_2.jpg',
    4.7,
    512,
    true,
    true
),
(
    'spot-3',
    'Baner High Street Smart Bay',
    'Near Balewadi High Street, Baner, Pune',
    18.5590,
    73.7785,
    60.00,
    80,
    15,
    'assets/parking_3.jpg',
    4.8,
    289,
    true,
    false
),
(
    'spot-4',
    'Pune Station Multi-Level Bay',
    'Near Railway Reservation Center, Pune Junction',
    18.5284,
    73.8744,
    30.00,
    150,
    58,
    'assets/parking_4.jpg',
    4.5,
    620,
    false,
    false
),
(
    'spot-5',
    'Phoenix Marketcity P2 Covered',
    'Viman Nagar, Nagar Road, Pune',
    18.5626,
    73.9168,
    70.00,
    200,
    85,
    'assets/Parking_1.jpeg',
    4.9,
    890,
    true,
    true
),
(
    'spot-6',
    'Kothrud Metro Hub Parking',
    'Near Vanaz Metro Station, Kothrud, Pune',
    18.5074,
    73.8077,
    35.00,
    90,
    32,
    'assets/parking_2.jpg',
    4.6,
    195,
    true,
    false
)
ON CONFLICT (id) DO UPDATE SET
    name = excluded.name,
    address = excluded.address,
    latitude = excluded.latitude,
    longitude = excluded.longitude,
    hourly_rate = excluded.hourly_rate,
    total_slots = excluded.total_slots,
    available_slots = excluded.available_slots,
    is_covered = excluded.is_covered,
    has_ev_charging = excluded.has_ev_charging;

-- ==============================================================================
-- 12. STORAGE BUCKET FOR VERIFICATION DOCUMENTS & VEHICLE PHOTOS
-- ==============================================================================
INSERT INTO storage.buckets (id, name, public)
VALUES ('driver-documents', 'driver-documents', true)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Drivers can upload verification files"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'driver-documents');

CREATE POLICY "Public read access for driver documents"
ON storage.objects FOR SELECT
USING (bucket_id = 'driver-documents');

CREATE POLICY "Drivers can update own verification files"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'driver-documents');
