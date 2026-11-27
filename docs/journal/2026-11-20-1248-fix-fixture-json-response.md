# Fix fixture JSON response decoding

- Date: 2026-11-20
- Plan: [plan file](../plans/2026-11-20-fix-fixture-json-response.md)

## Description

Prevent the Flutter web fixture flow from crashing when a Supabase response is
decoded as a JSON object instead of a collection.

## Content

- Added `normalizeSupabaseRows` at the Supabase match repository boundary.
- Applied normalization to team, match, innings, delivery, and team-player
  collection queries.
- Added regression tests for list, single-object, and invalid response shapes.

## Verification

- `git diff --check` — passed.
- `flutter test test/supabase_match_repository_test.dart` — not run because
  Flutter is not installed in the current environment.
- `flutter analyze` — not run because Flutter is not installed in the current
  environment.

## Notes

- Existing unrelated working-tree changes were preserved.
- The focused test and analyzer should be run through the documented Docker
  Flutter service once the Docker daemon is available.
