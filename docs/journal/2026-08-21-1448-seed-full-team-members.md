# Seed full team members

- Date: 2026-08-21
- Plan: [seed-full-team-members.md](../plans/2026-08-21-seed-full-team-members.md)

## Description

Completed the seeded Club rosters so every team has a full 11-player squad for match setup and scoring.

## Content

- Added deterministic local-only Auth identities 112–144.
- Added active Club memberships and player profiles for those identities.
- Added team-player assignments that bring all four teams to 11 members:
  - Himalayan Hawks: existing 3 plus players 112–119.
  - Gurkha Strikers: existing 3 plus players 120–127.
  - Everest Eagles: existing 3 plus players 128–135.
  - Kathmandu Kings: existing 2 plus players 136–144.
- Updated Supabase seed documentation to state the complete roster guarantee.

## Verification

- `git diff --check` — passed.
- Static seed checks — passed: stable `generate_series(112, 144)` aliases, ordered Auth/membership/player/team inserts, and four 11-player team mappings.
- Local Supabase reset/lint — not run: local Postgres was not available.

## Notes

- This repository currently seeds one demo Club containing four teams; no additional Clubs were added.
