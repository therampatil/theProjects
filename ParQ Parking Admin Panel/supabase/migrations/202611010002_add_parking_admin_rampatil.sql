-- Allow multiple active admins in admin_profiles
drop index if exists public.one_active_parq_admin;
create index if not exists admin_profiles_active_idx on public.admin_profiles (is_active);

-- Update trigger function to allow active admin profiles
create or replace function public.create_parq_admin_profile()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.admin_profiles (user_id, full_name, role, is_active)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', 'ParQ Administrator'),
    'admin',
    true
  )
  on conflict (user_id) do update
  set is_active = true,
      full_name = coalesce(excluded.full_name, public.admin_profiles.full_name),
      updated_at = now();
  return new;
end;
$$;

-- Create or update admin user: rampatil2703@gmail.com
do $$
declare
  v_user_id uuid;
  v_encrypted_pw text;
begin
  -- Check if user already exists
  select id into v_user_id from auth.users where email = 'rampatil2703@gmail.com';

  v_encrypted_pw := extensions.crypt('2703@admin', extensions.gen_salt('bf', 10));

  if v_user_id is null then
    v_user_id := gen_random_uuid();

    insert into auth.users (
      id,
      instance_id,
      aud,
      role,
      email,
      encrypted_password,
      email_confirmed_at,
      raw_app_meta_data,
      raw_user_meta_data,
      created_at,
      updated_at,
      confirmation_token,
      recovery_token,
      email_change_token_new,
      email_change
    ) values (
      v_user_id,
      '00000000-0000-0000-0000-000000000000',
      'authenticated',
      'authenticated',
      'rampatil2703@gmail.com',
      v_encrypted_pw,
      now(),
      '{"provider":"email","providers":["email"]}'::jsonb,
      '{"email":"rampatil2703@gmail.com","full_name":"Ram Patil","role":"admin"}'::jsonb,
      now(),
      now(),
      '',
      '',
      '',
      ''
    );

    insert into auth.identities (
      id,
      provider_id,
      user_id,
      identity_data,
      provider,
      last_sign_in_at,
      created_at,
      updated_at
    ) values (
      gen_random_uuid(),
      v_user_id::text,
      v_user_id,
      jsonb_build_object('sub', v_user_id::text, 'email', 'rampatil2703@gmail.com', 'full_name', 'Ram Patil'),
      'email',
      now(),
      now(),
      now()
    );
  else
    -- User exists, update password and confirmation
    update auth.users
    set encrypted_password = v_encrypted_pw,
        email_confirmed_at = coalesce(email_confirmed_at, now()),
        updated_at = now()
    where id = v_user_id;
  end if;

  -- Ensure user is in admin_profiles with is_active = true
  insert into public.admin_profiles (user_id, full_name, role, is_active)
  values (
    v_user_id,
    'Ram Patil',
    'admin',
    true
  )
  on conflict (user_id) do update
  set is_active = true,
      role = 'admin',
      updated_at = now();
end $$;
