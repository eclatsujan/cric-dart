# Add live scores and match history

- Date: 2026-09-03
- Plan: [feature plan](../features/live-score-and-history.md)

## Description

Added audience-facing live match and historical results views backed by the
existing match repository and score state.

## Content

- Added shared live/history match lists with loading, empty, error, refresh,
  and pull-to-refresh states.
- Added a read-only scorecard detail view for live and historical matches.
- Wired the Live Matches and Results destinations in the application menu.
- Added match lifecycle copying and mock transitions from scheduled to live
  on scoring, then to completed when the chase finishes.
- Added repository coverage for live and completed status transitions.

## Verification

- `git diff --check` — passed.
- `flutter analyze` — not run: Flutter SDK is not installed in the environment.
- `flutter test` — not run: Flutter SDK is not installed in the environment.

## Notes

- Supabase already persists live/completed match status, so no migration was
  required for this slice.
- Live updates currently use explicit refresh; realtime subscriptions remain a
  follow-up.
