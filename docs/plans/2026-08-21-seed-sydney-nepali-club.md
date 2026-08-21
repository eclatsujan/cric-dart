# Seed Sydney Nepali demo Club in Supabase

- Date: 2026-08-21
- Status: Complete

## Request

Move the synthetic Sydney Nepali Club and 11-player demo roster from mock data into `supabase/seed.sql`.

## Scope

- Keep the existing ruleset seed.
- Add an idempotent demo Club, owner membership, team, 11 players, and team-player roles.
- Resolve the owner from an existing `auth.users` row without creating credentials.
- Skip safely when no auth user exists.

## Affected files

- `supabase/seed.sql`
- `docs/journal/2026-08-21-<time>-seed-sydney-nepali-club.md`

## Verification

- Table and column references checked against the split migrations.
- `git diff --check` passed.
- `supabase db lint --local` was attempted but could not connect because the local database is not running on `127.0.0.1:54322`.
- The seed was not applied to the remote project.

## Risks

- The demo rows are synthetic and not an official tournament roster.
- The Club seed requires at least one existing auth user; no user is created by this seed.
