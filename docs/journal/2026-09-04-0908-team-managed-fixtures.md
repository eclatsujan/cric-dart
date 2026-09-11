# Add team-managed fixture authorization

- Date: 2026-09-04
- Plan: [team-managed fixtures](../features/team-managed-fixtures.md)

## Description

Moved fixture and scoring authorization toward teams so one user can manage
multiple teams without requiring Club Admin status for every fixture.

## Content

- Added the `team_managers` table, indexes, timestamps, and RLS policies.
- Added `can_manage_team` and `can_manage_match` authorization functions.
- Added team-manager access to team/player reads and match/innings/delivery
  writes while retaining Club Admin fallback.
- Added scheduled-match visibility for team managers.
- Removed the Flutter Club Admin-only gate from the Fixtures screen.
- Documented manager assignment and the same-Club fixture constraint.

## Verification

- `git diff --check` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test` — passed; 22 tests.
- `supabase db lint --local` — not completed: Supabase CLI could not write its
  telemetry file under `/Users/sujan/.supabase` due workspace permissions.

## Notes

- Both fixture teams must still belong to the same Club.
- Team-manager assignment UI remains a follow-up; assignment can currently be
  made by an authorized Club Admin using the documented SQL.
- The migration was not applied to a remote project automatically.
