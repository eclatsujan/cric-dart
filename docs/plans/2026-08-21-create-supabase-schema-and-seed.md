# Create initial Supabase schema and seed structure

- Date: 2026-08-21
- Status: Complete

## Request

Create the initial Supabase database structure and safe seed files based on the current cricket scoreboard application and documented features.

## Scope

- Add a Supabase migration for profiles, Clubs, memberships, teams, players, rulesets, matches, match squads, captaincy events, innings, deliveries, and audit events.
- Add RLS policies for public score viewing, Club-scoped access, Club Admin/Editor actions, and Super Admin access.
- Add helper functions and constraints for Club isolation and match-specific captaincy.
- Add seed data for rulesets only; do not invent remote users or seed data that requires unknown `auth.users` IDs.
- Add local usage notes and explicitly do not apply anything to the remote project.

## Assumptions

- Supabase Auth owns identities in `auth.users`; application profile data lives in `public.profiles`.
- A user may belong to multiple Clubs with different roles.
- Captaincy belongs to a team’s participation in a specific match.
- Score state is represented by ordered delivery events with derived summary fields.
- Public scorecards may be readable for published match states, while editing remains authenticated and Club-scoped.

## Affected files

- `supabase/migrations/20260821133000_initial_scoreboard_schema.sql`
- `supabase/seed.sql`
- `supabase/README.md`
- `docs/journal/2026-08-21-<time>-create-supabase-schema-and-seed.md`

## Implementation steps

1. Write the migration with tables, indexes, constraints, helper functions, triggers, and RLS policies. Done.
2. Write ruleset-only seed data and explain how authenticated demo data can be added safely later. Done.
3. Add local Supabase usage notes and remote-apply safety warnings. Done.
4. Validate SQL structure with available local tooling or static checks. Done with static checks; no local SQL parser or Supabase CLI is installed.
5. Record actual changes in the repository journal. Done.

## Risks and open decisions

- The migration is an initial domain structure, not a final production schema; score-event conflict handling and advanced competition rules need later migrations.
- Remote application requires an authenticated Supabase CLI/database connection and explicit review before any reset or destructive operation.
- RLS policies should receive positive and negative integration tests before production use.
