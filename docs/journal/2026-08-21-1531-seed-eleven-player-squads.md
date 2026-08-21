# Seed eleven-player squads

- Date: 2026-08-21
- Plan: [2026-08-21-seed-eleven-player-squads.md](../plans/2026-08-21-seed-eleven-player-squads.md)

## Description

Reduced the demo seed data to the standard 11-player roster per team in the seeded club.

## Content

- Removed the extra 145–160 demo Auth identities.
- Limited demo club memberships, player rows, and team-player rows to players 101–144.
- Updated the Supabase README to document four 11-player demo team rosters.

## Verification

- Confirmed all generated seed ranges end at 144.
- `git diff --check` passed.
- Supabase lint not run because the local Postgres service is not running.

## Notes

- The seeds are idempotent and suitable for a reset. They do not delete extra rows already present in an existing database.
