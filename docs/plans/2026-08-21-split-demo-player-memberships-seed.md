# Split demo player memberships seed

- Date: 2026-08-21
- Request: Put the demo player membership changes in a separate seed file.
- Scope: Supabase development seed organization and documentation; no schema or migration changes.

## Implementation

1. Keep the demo club and admin membership in `02_demo_club_and_memberships.sql`.
2. Move the 44 demo player membership rows into `04_demo_player_memberships.sql`.
3. Include the new seed after teams and players in `supabase/seed.sql` and document the order.

## Verification

- Review foreign-key ordering and deterministic upserts.
- `git diff --check`.
- Run Supabase lint if local Postgres is available.

## Notes

- This is a seed reorganization only; it does not alter the database schema.
