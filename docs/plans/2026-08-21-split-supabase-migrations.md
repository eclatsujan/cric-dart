# Split Supabase migrations by feature

- Date: 2026-08-21
- Status: Complete

## Request

Keep SQL changes in separate Supabase migrations for each feature instead of combining unrelated schema work into one migration.

## Scope

- Split the existing initial scoreboard migration into ordered feature migrations.
- Preserve the current schema, constraints, helper functions, triggers, and RLS behavior.
- Document the migration convention for future SQL changes.

## Assumptions

- Existing migration contents are the source of truth; this change is organizational, not a schema redesign.
- Supabase applies migration files in filename order, so timestamps will encode dependencies.
- The repository does not currently have a configured local Supabase database for executable migration tests.

## Affected files

- `supabase/migrations/20260821133000_core_extensions_and_profiles.sql`
- `supabase/migrations/20260821133100_clubs_and_memberships.sql`
- `supabase/migrations/20260821133200_teams_and_players.sql`
- `supabase/migrations/20260821133300_matches_and_captaincy.sql`
- `supabase/migrations/20260821133400_scoring_and_audit.sql`
- `supabase/migrations/20260821133500_access_policies.sql`
- `supabase/README.md`
- `docs/journal/2026-08-21-<time>-split-supabase-migrations.md`

## Implementation steps

1. Partition the existing migration into dependency-ordered feature files. Done.
2. Remove the monolithic migration after its contents are preserved in the new files. Done.
3. Document the separate-migration rule and ordering guidance. Done.
4. Run static checks for migration ordering, duplicate definitions, and balanced SQL blocks. Done; Supabase CLI lint was unavailable because this repository has no `supabase/config.toml` and the CLI could not write its telemetry file in the sandbox.
5. Record the actual changes and verification in the repository journal. Done.

## Verification

- `rg --files supabase/migrations`
- Static checks over migration contents and SQL block structure.
- Supabase CLI/database validation if available; otherwise record why it was not run.

## Risks and open decisions

- Existing environments that already applied the monolithic migration must not blindly replay the replacement files; deployments need a migration-history review or a clean baseline strategy.
- No destructive remote database operation is authorized by this request.
