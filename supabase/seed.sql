-- Supabase CLI seed entrypoint.
-- Keep child files ordered by their foreign-key dependencies.
\ir seeds/00_rulesets.sql
\ir seeds/01_demo_auth_users.sql
\ir seeds/02_demo_club_and_memberships.sql
\ir seeds/03_demo_teams_and_players.sql
\ir seeds/04_demo_player_memberships.sql
