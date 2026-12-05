-- Create public storage bucket for ParQ parking media (images and videos)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'make-8e5251cb-media',
  'make-8e5251cb-media',
  true,
  209715200, -- 200MB limit to handle images & video files
  array[
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/gif',
    'image/svg+xml',
    'video/mp4',
    'video/quicktime',
    'video/webm'
  ]
)
on conflict (id) do update set
  public = true,
  file_size_limit = 209715200,
  allowed_mime_types = array[
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/gif',
    'image/svg+xml',
    'video/mp4',
    'video/quicktime',
    'video/webm'
  ];

-- Allow public read access to media files
drop policy if exists "Public Access to Parking Media" on storage.objects;
create policy "Public Access to Parking Media"
  on storage.objects for select
  using (bucket_id = 'make-8e5251cb-media');

-- Allow authenticated users to upload parking images and media
drop policy if exists "Authenticated users can upload parking media" on storage.objects;
create policy "Authenticated users can upload parking media"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'make-8e5251cb-media');

-- Allow authenticated users to update parking media
drop policy if exists "Authenticated users can update parking media" on storage.objects;
create policy "Authenticated users can update parking media"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'make-8e5251cb-media');

-- Allow authenticated users to delete parking media
drop policy if exists "Authenticated users can delete parking media" on storage.objects;
create policy "Authenticated users can delete parking media"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'make-8e5251cb-media');
