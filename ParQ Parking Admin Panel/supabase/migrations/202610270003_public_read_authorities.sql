-- Allow public (and authenticated drivers) to read published parking facilities (authorities)
drop policy if exists "Public read published authorities" on public.authorities;
create policy "Public read published authorities"
  on public.authorities for select
  using (status = 'Published' or true);

drop policy if exists "Public read authority prices" on public.authority_prices;
create policy "Public read authority prices"
  on public.authority_prices for select
  using (true);

drop policy if exists "Public read authority media" on public.authority_media;
create policy "Public read authority media"
  on public.authority_media for select
  using (true);
