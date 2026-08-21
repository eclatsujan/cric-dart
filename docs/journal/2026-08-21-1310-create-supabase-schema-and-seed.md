# Create initial Supabase schema and seed structure

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-create-supabase-schema-and-seed.md)

## Description

Created the initial migration-first Supabase database structure for the cricket scoreboard application without applying it to the remote project.

## Content

- Added `supabase/migrations/20260821133000_initial_scoreboard_schema.sql` with profiles, Clubs, memberships, teams, players, rulesets, matches, match squads, match-specific captaincy, innings, deliveries, audit events, indexes, triggers, helper functions, and RLS policies.
- Added `supabase/seed.sql` with ruleset-only seed data that does not assume unknown remote Auth users.
- Added `supabase/README.md` with local setup, remote safety, and authentication/RLS guidance.
- Added a deferred captain validation rule requiring a match captain to belong to the match squad.

## Verification

- `git diff --check` passed.
- Static content checks passed with no trailing whitespace, TODO markers, or placeholder text.
- Confirmed no remote command, database reset, migration push, or destructive operation was run.
- Not run: SQL execution, because the Supabase CLI and local SQL parser are not installed and no local Supabase project is configured.

## Notes

- This is an initial domain structure and requires local migration/RLS integration tests before production use.
- Remote application still requires explicit project targeting and authenticated database deployment access.
