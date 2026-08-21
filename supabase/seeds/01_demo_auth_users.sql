-- Local-only development identities. These have no usable passwords and must
-- never be promoted to production seed data.
insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at
)
values
  ('10000000-0000-4000-8000-000000000010', 'authenticated', 'authenticated', 'demo-club-admin@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Demo Club Admin"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000101', 'authenticated', 'authenticated', 'demo-player-01@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Aashish Karki"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000102', 'authenticated', 'authenticated', 'demo-player-02@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Bibek Shrestha"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000103', 'authenticated', 'authenticated', 'demo-player-03@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Nabin Gurung"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000104', 'authenticated', 'authenticated', 'demo-player-04@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Suman Thapa"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000105', 'authenticated', 'authenticated', 'demo-player-05@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Prakash Rai"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000106', 'authenticated', 'authenticated', 'demo-player-06@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Rojan Adhikari"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000107', 'authenticated', 'authenticated', 'demo-player-07@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Kiran Tamang"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000108', 'authenticated', 'authenticated', 'demo-player-08@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Dipesh Bista"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000109', 'authenticated', 'authenticated', 'demo-player-09@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Manoj Khadka"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000110', 'authenticated', 'authenticated', 'demo-player-10@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Roshan Lama"}'::jsonb, now(), now()),
  ('10000000-0000-4000-8000-000000000111', 'authenticated', 'authenticated', 'demo-player-11@example.test', '', now(), '{"provider":"email","providers":["email"]}'::jsonb, '{"display_name":"Sandesh KC"}'::jsonb, now(), now())
on conflict (id) do update
set email = excluded.email,
    raw_user_meta_data = excluded.raw_user_meta_data,
    updated_at = excluded.updated_at;

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at
)
select
  ('10000000-0000-4000-8000-' || lpad(player_number::text, 12, '0'))::uuid,
  'authenticated',
  'authenticated',
  'demo-player-' || lpad(player_number::text, 3, '0') || '@example.test',
  '',
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  jsonb_build_object('display_name', 'Demo Player ' || lpad(player_number::text, 3, '0')),
  now(),
  now()
from generate_series(112, 144) as series(player_number)
on conflict (id) do update
set email = excluded.email,
    raw_user_meta_data = excluded.raw_user_meta_data,
    updated_at = excluded.updated_at;
