# Split demo player memberships seed

- Date: 2026-08-21
- Plan: [2026-08-21-split-demo-player-memberships-seed.md](../plans/2026-08-21-split-demo-player-memberships-seed.md)

## Description

Separated the 11-player demo membership records from the demo club/admin seed.

## Content

- `02_demo_club_and_memberships.sql` now creates the demo club and admin membership only.
- Added `04_demo_player_memberships.sql` for the 44 player memberships.
- Added the new seed to `supabase/seed.sql` after player/team creation and documented the order.

## Verification

- Reviewed foreign-key ordering and deterministic `ON CONFLICT` handling.
- `git diff --check` passed.
- Supabase lint not run: the CLI was blocked writing telemetry outside the workspace before the database check.

## Notes

- Run the root `supabase/seed.sql` entrypoint so all four seed files execute in order.
