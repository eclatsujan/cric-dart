# Cross-browser live score sync

- Date: 2026-10-13
- Plan: [cross-browser live score sync](../plans/2026-10-13-cross-browser-live-score-sync.md)

## Description

Make score changes recorded in one browser visible promptly in another browser
using the same Supabase account and match.

## Content

- Added `watchMatchChanges` to the match repository contract.
- Added Supabase Postgres Changes listeners for match lifecycle and innings
  score updates, with cancellation cleanup.
- Added mock repository notifications and a focused repository test.
- Updated live lists, read-only scorecards, and scoring screens to refresh on
  change events while retaining polling fallback.
- Marked Supabase matches live on their first recorded delivery, matching mock
  behavior.
- Added a forward migration publishing `matches` and `innings` through
  `supabase_realtime`.

## Verification

- `git diff --check` — passed for the files changed by this plan.
- `flutter analyze` — not run: Flutter is unavailable in the environment.
- `flutter test` — not run: Flutter is unavailable in the environment.
- SQL validation — not run: `psql` is unavailable in the environment.

## Notes

- Apply the new migration to the Supabase project before expecting Postgres
  Changes events in deployed browsers.
- The worktree already contains unrelated unresolved conflicts in
  `lib/screens/fixtures_screen.dart` and `pubspec.lock`; those files were not
  modified by this change.
