-- ==============================================================================
-- PARQ DRIVER & PARKING SYSTEM - SUPABASE DATABASE SCHEMA
-- Run this in your Supabase SQL Editor (Dashboard -> SQL Editor -> New Query)
-- ==============================================================================

-- 1. Create Profiles Table (Linked to Supabase Auth users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  full_name TEXT,
  phone_number TEXT,
  avatar_url TEXT,
  role TEXT DEFAULT 'driver' CHECK (role IN ('driver', 'authority', 'host')),
  driving_license_number TEXT,
  driving_license_url TEXT,
  id_document_type TEXT DEFAULT 'Aadhaar' CHECK (id_document_type IN ('Aadhaar', 'PAN')),
  id_document_number TEXT,
  id_document_url TEXT,
  verification_status TEXT DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'rejected')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Create Vehicles Table (Driver cars / bikes)
CREATE TABLE IF NOT EXISTS public.vehicles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  vehicle_type TEXT DEFAULT 'Car' CHECK (vehicle_type IN ('Car', 'Bike', 'SUV', 'Truck')),
  license_plate TEXT NOT NULL,
  brand TEXT NOT NULL,
  model TEXT NOT NULL,
  color TEXT,
  vehicle_photo_url TEXT,
  is_verified BOOLEAN DEFAULT false,
  is_default BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Create Parking Spots Table (For Home / Discovery screen)
CREATE TABLE IF NOT EXISTS public.parking_spots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  hourly_rate NUMERIC(10, 2) NOT NULL DEFAULT 40.00,
  total_slots INTEGER NOT NULL DEFAULT 50,
  available_slots INTEGER NOT NULL DEFAULT 20,
  image_url TEXT,
  rating NUMERIC(3, 2) DEFAULT 4.8,
  reviews_count INTEGER DEFAULT 120,
  is_covered BOOLEAN DEFAULT TRUE,
  has_ev_charging BOOLEAN DEFAULT FALSE,
  has_security BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Create Bookings Table (For Book Now / Checkout / Ticket screens)
CREATE TABLE IF NOT EXISTS public.bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  parking_spot_id UUID NOT NULL REFERENCES public.parking_spots(id) ON DELETE CASCADE,
  vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE SET NULL,
  booking_code TEXT UNIQUE NOT NULL,
  start_time TIMESTAMP WITH TIME ZONE NOT NULL,
  end_time TIMESTAMP WITH TIME ZONE NOT NULL,
  duration_hours INTEGER NOT NULL,
  total_amount NUMERIC(10, 2) NOT NULL,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'cancelled')),
  payment_method TEXT DEFAULT 'UPI',
  qr_code_data TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ==============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_spots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- Profiles: Anyone authenticated can read profiles, users can update their own
CREATE POLICY "Users can view own profile" 
  ON public.profiles FOR SELECT 
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" 
  ON public.profiles FOR UPDATE 
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" 
  ON public.profiles FOR INSERT 
  WITH CHECK (auth.uid() = id);

-- Vehicles: Users can manage their own vehicles
CREATE POLICY "Users can view own vehicles" 
  ON public.vehicles FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own vehicles" 
  ON public.vehicles FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own vehicles" 
  ON public.vehicles FOR UPDATE 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own vehicles" 
  ON public.vehicles FOR DELETE 
  USING (auth.uid() = user_id);

-- Parking Spots: Publicly readable for drivers
CREATE POLICY "Parking spots are readable by everyone" 
  ON public.parking_spots FOR SELECT 
  TO authenticated, anon 
  USING (true);

-- Bookings: Users can see and create their own bookings
CREATE POLICY "Users can view own bookings" 
  ON public.bookings FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own bookings" 
  ON public.bookings FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own bookings" 
  ON public.bookings FOR UPDATE 
  USING (auth.uid() = user_id);

-- ==============================================================================
-- AUTOMATIC PROFILE TRIGGER ON SIGNUP
-- Automatically creates a profile row in public.profiles when an auth user registers
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    new.id,
    new.email,
    COALESCE(new.raw_user_meta_data->>'full_name', ''),
    COALESCE(new.raw_user_meta_data->>'role', 'driver')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ==============================================================================
-- SEED DATA FOR PARKING SPOTS (For testing discovery immediately)
-- ==============================================================================

INSERT INTO public.parking_spots (name, address, latitude, longitude, hourly_rate, total_slots, available_slots, rating, reviews_count, is_covered, has_ev_charging)
VALUES
  ('Phoenix Mall Smart Parking', 'Viman Nagar, Pune', 18.5626, 73.9168, 50.00, 120, 34, 4.9, 340, true, true),
  ('Metro Station Multi-level', 'Kalyani Nagar, Pune', 18.5463, 73.9034, 30.00, 80, 12, 4.7, 185, true, false),
  ('City Center Covered Bay', 'Shivaji Nagar, Pune', 18.5314, 73.8446, 40.00, 60, 25, 4.8, 92, true, true),
  ('Express Way Highway Lot', 'Baner, Pune', 18.5590, 73.7868, 25.00, 150, 68, 4.6, 210, false, false)
ON CONFLICT DO NOTHING;

-- ==============================================================================
-- STORAGE BUCKET FOR VERIFICATION DOCUMENTS & VEHICLE PHOTOS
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
