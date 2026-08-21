# Seed Sydney Nepali demo Club in Supabase

- Date: 2026-08-21
- Plan: [Seed Sydney Nepali demo Club](../plans/2026-08-21-seed-sydney-nepali-club.md)

## Description

Moved the synthetic Sydney Nepali community Club and 11-player development roster into the Supabase seed workflow.

## Content

- Kept the existing ruleset seed.
- Added an idempotent seed block for one demo Club, owner membership, one XI team, 11 players, and team-player cricket roles.
- Resolved the Club owner from the first existing `auth.users` row instead of creating credentials or embedding a user UUID.
- Added a safe notice-and-skip path when no auth user exists.
- Used fixed UUIDs so repeated seeding updates the same development records.

## Verification

- `git diff --check` — passed.
- Split migration table and column references — checked.
- `supabase db lint --local` — not completed because the local Postgres service is not running at `127.0.0.1:54322`.

## Notes

- This is synthetic development data, not an official tournament roster.
- The seed has not been applied to the remote Supabase project.
- After creating a test auth user, run the seed against the intended environment. Starting local Supabase requires Docker.
