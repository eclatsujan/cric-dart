# Seed demo users and teams

- Date: 2026-08-21
- Plan: [seed-demo-users-and-teams.md](../plans/2026-08-21-seed-demo-users-and-teams.md)

## Description

Expanded the local Supabase seed data so demo players are Auth-backed users and the demo Club has four team rosters.

## Content

- Added deterministic `.test` Auth identities for one demo Club admin and eleven demo players, without usable passwords.
- Linked each demo player to its Auth identity through `players.profile_id`.
- Added active player Club memberships.
- Added four teams and distributed the eleven players across them with cricket roles.
- Updated `supabase/README.md` to document the local-only Auth seed behavior.

## Verification

- `git diff --check` — passed.
- Static seed review — passed: deterministic IDs, conflict handling, foreign-key insertion order, and no real credentials.
- `supabase db lint` — not run successfully: local Postgres was unavailable at `127.0.0.1:54322`.

## Notes

- Start the local Supabase stack with `supabase start` before applying or linting the seed.
- These fake Auth identities are not suitable for remote or production environments.
