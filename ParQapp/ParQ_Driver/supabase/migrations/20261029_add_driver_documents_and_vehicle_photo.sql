-- ==============================================================================
-- MIGRATION: ADD DRIVER VERIFICATION DOCUMENTS & VEHICLE PHOTO
-- Target: Supabase Project wjgkarxebounzbftfvpd (Driver & App Database)
-- ==============================================================================

-- 1. Add verification document columns to public.profiles
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS driving_license_number TEXT,
ADD COLUMN IF NOT EXISTS driving_license_url TEXT,
ADD COLUMN IF NOT EXISTS id_document_type TEXT DEFAULT 'Aadhaar' CHECK (id_document_type IN ('Aadhaar', 'PAN')),
ADD COLUMN IF NOT EXISTS id_document_number TEXT,
ADD COLUMN IF NOT EXISTS id_document_url TEXT,
ADD COLUMN IF NOT EXISTS verification_status TEXT DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'rejected'));

-- 2. Add vehicle photo column to public.vehicles
ALTER TABLE public.vehicles
ADD COLUMN IF NOT EXISTS vehicle_photo_url TEXT,
ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT false;

-- 3. Create Storage Bucket for Driver Verification Documents & Vehicle Photos
INSERT INTO storage.buckets (id, name, public)
VALUES ('driver-documents', 'driver-documents', true)
ON CONFLICT (id) DO NOTHING;

-- 4. Storage Access Policies
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE tablename = 'objects' AND policyname = 'Drivers can upload verification files'
  ) THEN
    CREATE POLICY "Drivers can upload verification files"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'driver-documents');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE tablename = 'objects' AND policyname = 'Public read access for driver documents'
  ) THEN
    CREATE POLICY "Public read access for driver documents"
    ON storage.objects FOR SELECT
    USING (bucket_id = 'driver-documents');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE tablename = 'objects' AND policyname = 'Drivers can update own verification files'
  ) THEN
    CREATE POLICY "Drivers can update own verification files"
    ON storage.objects FOR UPDATE
    TO authenticated
    USING (bucket_id = 'driver-documents');
  END IF;
END $$;

