# Harden Supabase row decoding

- Date: 2026-11-27
- Plan: [plan file](../plans/2026-11-27-harden-supabase-row-decoding.md)

## Description

Extend the fixture JSON decoding fix to the club-loading path that runs before
the fixture screen can create or reload a match.

## Content

- Moved `normalizeSupabaseRows` into a shared Supabase adapter utility.
- Applied it to club and club-player collection queries in addition to the
  existing match, innings, delivery, and team-player queries.
- Kept the existing focused regression tests pointed at the shared utility.

## Verification

- `git diff --check` — passed.
- `flutter test test/supabase_match_repository_test.dart` — not run; Flutter is
  not installed.
- `flutter analyze` — not run; Flutter is not installed.
- `docker info` — unavailable because the Docker daemon is not running.

## Notes

- Unrelated working-tree changes were preserved and excluded from the focused
  commit.
