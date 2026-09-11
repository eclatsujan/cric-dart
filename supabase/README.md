# Supabase database structure

This directory contains the database structure for the cricket scoreboard.

## Migration convention

Create a separate migration for each feature or cohesive schema change. Keep migrations small, name them with an ordered timestamp and feature slug, and place shared dependencies before migrations that reference them. Do not add unrelated tables, policies, or functions to an existing feature migration.

## Contents

- `migrations/20260821133000_core_extensions_and_profiles.sql`: extensions, profiles, rulesets, and shared auth helpers.
- `migrations/20260821133100_clubs_and_memberships.sql`: clubs, memberships, and club access helpers.
- `migrations/20260821133200_teams_and_players.sql`: teams, players, and team rosters.
- `migrations/20260821133300_matches_and_captaincy.sql`: matches, match squads, and captaincy events.
- `migrations/20260821133400_scoring_and_audit.sql`: innings, deliveries, audit events, and scoring constraints.
- `migrations/20260821133500_access_policies.sql`: RLS enablement and access policies for the schema.
- `migrations/20260821133700_live_scoring_rules.sql`: delivery validation for legal balls, extras, and consecutive-over bowler rules.
- `migrations/20260904090000_team_managers_and_team_fixture_policies.sql`: team managers and team-aware fixture/scoring authorization.
- `migrations/20260911140000_cross_club_fixture_policies.sql`: cross-Club fixture validation and active-team discovery.
- `seed.sql`: CLI entrypoint that includes the ordered development seeds.
- `seeds/00_rulesets.sql`: ruleset reference data.
- `seeds/01_demo_auth_users.sql`: local-only demo Auth identities for the admin and 11-player team squads.
- `seeds/02_demo_club_and_memberships.sql`: demo Club and admin membership.
- `seeds/03_demo_teams_and_players.sql`: four demo teams with complete 11-player rosters.
- `seeds/04_demo_player_memberships.sql`: memberships for the 44 demo players.

## Local use

Install the Supabase CLI, authenticate locally, and review the migration before running a local reset:

```bash
supabase start
supabase db reset
```

The current repository does not include a `supabase/config.toml`, so local CLI initialization is still required before these commands can run.

For local static OTP testing, add the mapping to the generated
`supabase/config.toml` (never commit real test phone numbers or production
codes):

```toml
[auth.sms.test_otp]
"+61412345678" = "123456"
```

Restart the local Supabase stack after changing this setting. The Flutter app
still sends the entered code through `verifyOTP`; Supabase Auth validates the
mapping and creates the real session.

For a hosted Supabase project, configure the test phone number and fixed OTP
in the project Auth/Phone provider settings instead. Do not add the static
code to Flutter code, migrations, seeds, or the tracked `.env.example`.

## Remote use

Do not run a remote reset for this project. A reset can destroy existing data. After reviewing the migration and confirming the target project, use the Supabase CLI/database connection to apply migrations in a controlled deployment workflow.

The seed entrypoint includes deterministic local-only `auth.users` records for the demo Club admin and players. Child files are ordered by foreign-key dependency and have no usable passwords; never apply these demo seeds to a production project or use the `.test` identities as real accounts.

Run the root entrypoint for a complete reset:

```bash
supabase db reset
```

Do not run `seeds/03_demo_teams_and_players.sql` by itself; it requires the Auth identities created by `seeds/01_demo_auth_users.sql`.

If an environment has already applied an earlier migration set, review its migration history before applying these files. Do not replay replacement migrations against a populated remote database without an explicit baseline or forward-migration strategy.

## Security notes

- Auth identities remain in `auth.users`; application profile data is in `public.profiles`.
- Club access is scoped through `club_memberships` and RLS helper functions.
- Team access is scoped through `team_managers`; a user may manage multiple teams, and a manager of either participating team may create or score a fixture between active Clubs.
- Public score reads are limited to published match states.
- Service-role keys and database passwords must never be placed in the Flutter app or committed environment files.
