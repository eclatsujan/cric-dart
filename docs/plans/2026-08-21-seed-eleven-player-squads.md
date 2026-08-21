# Seed eleven-player squads

- Date: 2026-08-21
- Request: Provide seed data with 11 players in each demo team/club roster.
- Scope: Development seed files and Supabase README only; no schema or migration changes.
- Assumption: “Each club” refers to the four demo teams under the seeded Sydney Nepali demo club. Each team will have exactly 11 players.

## Implementation

1. Keep the 11 base player Auth identities and the existing 112–144 generated identities.
2. Remove the additional 145–160 Auth, membership, player, and team-player seed blocks.
3. Update the seed documentation to describe 11-player team rosters.

## Verification

- Static range/count review of the ordered seed files.
- `git diff --check`.
- Run Supabase lint if the local database is available; otherwise report the limitation.

## Notes

- The seed is intended for reset/rebuild workflows. Existing rows in an already populated database are not deleted by seed scripts.
