# Build the live match view

- Date: 2026-09-03
- Plan: [live match view](../features/live-match-view.md)

## Description

Implemented the first usable Live Matches scoreboard experience.

## Content

- Live and historical match cards now load and display current score,
  wickets, and overs.
- Live match lists refresh every five seconds while open.
- Live scorecard detail refreshes every five seconds and remains read-only.
- Added safe lifecycle handling for refresh timers and concurrent requests.

## Verification

- `git diff --check` — passed.
- `docker compose config` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test` — passed; 21 tests.

## Notes

- Polling is used for now; Supabase Realtime is a future optimization.
- Ball-by-ball commentary and player-level scorecards remain separate follow-up
  features.
