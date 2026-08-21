-- Synthetic Sydney Nepali community demo data. This is not an official
-- tournament roster and contains no real contact data.
do $$
declare
  seed_owner_id uuid := '10000000-0000-4000-8000-000000000010';
  seed_club_id uuid := '10000000-0000-4000-8000-000000000001';
begin
  insert into public.clubs (
    id, owner_id, name, slug, location, timezone, status
  )
  values (
    seed_club_id,
    seed_owner_id,
    'Sydney Nepali Community Cricket Club (Demo)',
    'sydney-nepali-community-demo',
    'Granville, Sydney, NSW',
    'Australia/Sydney',
    'active'
  )
  on conflict (id) do update
  set owner_id = excluded.owner_id,
      name = excluded.name,
      location = excluded.location,
      timezone = excluded.timezone,
      status = excluded.status;

  insert into public.club_memberships (club_id, user_id, role, status, invited_by)
  values (seed_club_id, seed_owner_id, 'admin', 'active', seed_owner_id)
  on conflict (club_id, user_id) do update
  set role = excluded.role,
      status = excluded.status,
      invited_by = excluded.invited_by;

end;
$$;
