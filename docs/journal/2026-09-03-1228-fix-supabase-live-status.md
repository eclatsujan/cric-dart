# Fix Supabase live match visibility

- Date: 2026-09-03
- Plan: [Supabase live status plan](../plans/2026-09-03-fix-supabase-live-status.md)

## Description

Fixed live-match filtering so a Supabase fixture appears in Live Matches after
the first score is recorded.

## Content

- Updated `SupabaseMatchRepository.recordDelivery` to set the parent match
  status to `live` after a non-final delivery.
- Preserved the existing completed-match transition and completion timestamp.

## Verification

- `git diff --check` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test` — passed; 21 tests.

## Notes

- Existing fixtures remain `scheduled` until scoring begins.
- The app must be running with Supabase configuration, not the default mock
  mode, for this persistence behavior.
