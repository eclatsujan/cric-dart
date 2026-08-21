# Fix seed Auth dependency error

- Date: 2026-08-21
- Plan: [fix-seed-auth-dependency.md](../plans/2026-08-21-fix-seed-auth-dependency.md)

## Description

Replaced the opaque player profile foreign-key failure with an explicit prerequisite check and documented the correct seed entrypoint.

## Content

- Added a bounded Auth-user check for demo player IDs 112–144 before team/player inserts.
- Added an actionable error directing developers to run the root `supabase/seed.sql` manifest.
- Documented that `03_demo_teams_and_players.sql` depends on `01_demo_auth_users.sql`.

## Verification

- `git diff --check` — passed.
- Static seed-order and prerequisite checks — passed.
- Local Supabase reset/lint — not run: local Postgres was unavailable.

## Notes

- Run `supabase db reset` from the project root; do not execute the child team/player seed by itself.
