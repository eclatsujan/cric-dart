# Seed full team members

- Date: 2026-08-21
- Request: Create full team members for all seeded teams based on match requirements.
- Scope: Development seed data only; no schema or application changes.

## Assumptions

- “All clubs” refers to the four teams currently seeded under the Sydney Nepali Community demo Club.
- Each team should have 11 distinct Auth-backed players, enough for a complete cricket squad and the 10-wicket innings rule.
- Existing players 101–111 remain assigned to Himalayan Hawks; new stable identities 112–144 fill the other three teams.

## Affected files

- `supabase/seeds/01_demo_auth_users.sql`
- `supabase/seeds/02_demo_club_and_memberships.sql`
- `supabase/seeds/03_demo_teams_and_players.sql`

## Implementation steps

1. Add 33 deterministic local-only demo Auth identities.
2. Add their active player memberships to the seeded Club.
3. Add 33 player profiles and assign 11 players to each remaining team.
4. Keep stable IDs, conflict handling, seed order, and synthetic-data labeling.

## Verification

- Static counts and identifier checks: 44 players, 44 team-player rows, 44 player memberships, and 4 teams.
- `git diff --check`.
- Local Supabase reset/lint if Postgres is available.

## Risks and limitations

- Fake Auth identities are local-only and have no usable credentials.
- The seed currently contains one Club with four teams; adding additional Clubs is outside this request.
