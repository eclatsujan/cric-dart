-- Synthetic demo player memberships for the four 11-player teams.
-- Auth users are created by 01_demo_auth_users.sql and the club by
-- 02_demo_club_and_memberships.sql.
do $$
declare
  seed_owner_id uuid := '10000000-0000-4000-8000-000000000010';
  seed_club_id uuid := '10000000-0000-4000-8000-000000000001';
begin
  insert into public.club_memberships (club_id, user_id, role, status, invited_by)
  values
    (seed_club_id, '10000000-0000-4000-8000-000000000101', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000102', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000103', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000104', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000105', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000106', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000107', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000108', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000109', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000110', 'player', 'active', seed_owner_id),
    (seed_club_id, '10000000-0000-4000-8000-000000000111', 'player', 'active', seed_owner_id)
  on conflict (club_id, user_id) do update
  set role = excluded.role,
      status = excluded.status,
      invited_by = excluded.invited_by;

  insert into public.club_memberships (club_id, user_id, role, status, invited_by)
  select
    seed_club_id,
    ('10000000-0000-4000-8000-' || lpad(player_number::text, 12, '0'))::uuid,
    'player',
    'active',
    seed_owner_id
  from generate_series(112, 144) as series(player_number)
  on conflict (club_id, user_id) do update
  set role = excluded.role,
      status = excluded.status,
      invited_by = excluded.invited_by;
end;
$$;
