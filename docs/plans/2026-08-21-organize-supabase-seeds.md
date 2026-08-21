# Organize Supabase seeds

- Date: 2026-08-21
- Request: Update the Supabase seeding skill and split each development seed concern into separate files under `supabase/seeds/`.
- Scope: Seed organization, seed entrypoint documentation, and the repository-local seeding skill.

## Assumptions

- `supabase/seed.sql` remains the Supabase CLI entrypoint and includes the ordered files from `supabase/seeds/`.
- Seed files execute in dependency order and may share stable IDs, but should not rely on PL/pgSQL variables from another file.
- Existing demo behavior and records remain unchanged.

## Affected files

- `supabase/seed.sql`
- `supabase/seeds/00_rulesets.sql`
- `supabase/seeds/01_demo_auth_users.sql`
- `supabase/seeds/02_demo_club_and_memberships.sql`
- `supabase/seeds/03_demo_teams_and_players.sql`
- `supabase/seeds/04_demo_fixtures_and_scores.sql`
- `supabase/README.md`
- `.agents/skills/supabase-migrations-and-seeding/SKILL.md`

## Implementation steps

1. Split the current monolithic seed into ordered, focused seed files.
2. Replace the root seed body with an ordered `psql` include manifest.
3. Update documentation and the skill’s file conventions, dependency rules, and verification guidance.
4. Check include paths, stable identifiers, SQL formatting, and that no seed content was lost.

## Verification

- Static seed/include and identifier checks.
- `git diff --check`.
- Local Supabase reset/lint if the local database is available; otherwise document the limitation.

## Risks and open decisions

- The Supabase CLI executes the root seed entrypoint; direct execution of a child seed file is not expected to work unless its prerequisites already exist.
- The existing fake Auth identities remain local-only development data.
