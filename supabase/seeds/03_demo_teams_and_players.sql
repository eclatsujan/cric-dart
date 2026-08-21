do $$
declare
  seed_club_id uuid := '10000000-0000-4000-8000-000000000001';
begin
  if exists (
    select 1
    from generate_series(112, 144) as series(player_number)
    where not exists (
      select 1
      from auth.users
      where id = ('10000000-0000-4000-8000-' || lpad(player_number::text, 12, '0'))::uuid
    )
  ) then
    raise exception
      'Missing demo Auth users 112-144. Run supabase/seed.sql so 01_demo_auth_users.sql runs before 03_demo_teams_and_players.sql.';
  end if;

  insert into public.teams (id, club_id, name, season)
  values
    ('10000000-0000-4000-8000-000000000002', seed_club_id, 'Himalayan Hawks', '2025-26'),
    ('10000000-0000-4000-8000-000000000003', seed_club_id, 'Gurkha Strikers', '2025-26'),
    ('10000000-0000-4000-8000-000000000004', seed_club_id, 'Everest Eagles', '2025-26'),
    ('10000000-0000-4000-8000-000000000005', seed_club_id, 'Kathmandu Kings', '2025-26')
  on conflict (id) do update
  set club_id = excluded.club_id,
      name = excluded.name,
      season = excluded.season;

  insert into public.players (id, profile_id, display_name)
  values
    ('10000000-0000-4000-8000-000000000101', '10000000-0000-4000-8000-000000000101', 'Aashish Karki'),
    ('10000000-0000-4000-8000-000000000102', '10000000-0000-4000-8000-000000000102', 'Bibek Shrestha'),
    ('10000000-0000-4000-8000-000000000103', '10000000-0000-4000-8000-000000000103', 'Nabin Gurung'),
    ('10000000-0000-4000-8000-000000000104', '10000000-0000-4000-8000-000000000104', 'Suman Thapa'),
    ('10000000-0000-4000-8000-000000000105', '10000000-0000-4000-8000-000000000105', 'Prakash Rai'),
    ('10000000-0000-4000-8000-000000000106', '10000000-0000-4000-8000-000000000106', 'Rojan Adhikari'),
    ('10000000-0000-4000-8000-000000000107', '10000000-0000-4000-8000-000000000107', 'Kiran Tamang'),
    ('10000000-0000-4000-8000-000000000108', '10000000-0000-4000-8000-000000000108', 'Dipesh Bista'),
    ('10000000-0000-4000-8000-000000000109', '10000000-0000-4000-8000-000000000109', 'Manoj Khadka'),
    ('10000000-0000-4000-8000-000000000110', '10000000-0000-4000-8000-000000000110', 'Roshan Lama'),
    ('10000000-0000-4000-8000-000000000111', '10000000-0000-4000-8000-000000000111', 'Sandesh KC')
  on conflict (id) do update
  set profile_id = excluded.profile_id,
      display_name = excluded.display_name;

  insert into public.players (id, profile_id, display_name)
  select
    ('10000000-0000-4000-8000-' || lpad(player_number::text, 12, '0'))::uuid,
    ('10000000-0000-4000-8000-' || lpad(player_number::text, 12, '0'))::uuid,
    'Demo Player ' || lpad(player_number::text, 3, '0')
  from generate_series(112, 144) as series(player_number)
  on conflict (id) do update
  set profile_id = excluded.profile_id,
      display_name = excluded.display_name;

  insert into public.team_players (team_id, player_id, cricket_role, status)
  values
    ('10000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000101', 'all_rounder', 'active'),
    ('10000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000102', 'batter', 'active'),
    ('10000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000103', 'wicketkeeper', 'active'),
    ('10000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000104', 'bowler', 'active'),
    ('10000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000105', 'batter', 'active'),
    ('10000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000106', 'all_rounder', 'active'),
    ('10000000-0000-4000-8000-000000000004', '10000000-0000-4000-8000-000000000107', 'bowler', 'active'),
    ('10000000-0000-4000-8000-000000000004', '10000000-0000-4000-8000-000000000108', 'batter', 'active'),
    ('10000000-0000-4000-8000-000000000004', '10000000-0000-4000-8000-000000000109', 'bowler', 'active'),
    ('10000000-0000-4000-8000-000000000005', '10000000-0000-4000-8000-000000000110', 'all_rounder', 'active'),
    ('10000000-0000-4000-8000-000000000005', '10000000-0000-4000-8000-000000000111', 'batter', 'active')
  on conflict (team_id, player_id) do update
  set cricket_role = excluded.cricket_role,
      status = excluded.status;

  insert into public.team_players (team_id, player_id, cricket_role, status)
  select
    case
      when player_number between 112 and 119 then '10000000-0000-4000-8000-000000000002'::uuid
      when player_number between 120 and 127 then '10000000-0000-4000-8000-000000000003'::uuid
      when player_number between 128 and 135 then '10000000-0000-4000-8000-000000000004'::uuid
      else '10000000-0000-4000-8000-000000000005'::uuid
    end,
    ('10000000-0000-4000-8000-' || lpad(player_number::text, 12, '0'))::uuid,
    case player_number % 4
      when 0 then 'batter'
      when 1 then 'bowler'
      when 2 then 'all_rounder'
      else 'wicketkeeper'
    end,
    'active'
  from generate_series(112, 144) as series(player_number)
  on conflict (team_id, player_id) do update
  set cricket_role = excluded.cricket_role,
      status = excluded.status;

end;
$$;
