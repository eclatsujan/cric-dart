# Live scores and match history

- Priority: P0
- Status: Planned
- Owner: Audience and Club users

## Request

Add live score viewing and historical match viewing to the existing cricket
scoreboard application.

## Goals

- Give users a dedicated list of matches currently in progress.
- Give users a dedicated historical results list for completed and terminal
  matches.
- Allow either list to open a read-only score summary without exposing scoring
  controls.
- Keep local mock mode and Supabase mode aligned on match lifecycle status.

## Non-goals

- Ball-by-ball commentary, player statistics, or push notifications.
- Score corrections, publishing/finalization, or new database tables.
- Background realtime subscriptions; manual refresh is sufficient for this
  slice.

## Requirements and assumptions

- Live matches are matches with `MatchStatus.live`.
- History includes completed, abandoned, and no-result matches; drafts,
  scheduled, and cancelled matches are excluded.
- The existing `MatchRepository.getScore` remains the source for the current
  innings summary.
- A mock match becomes live on its first recorded delivery and completed when
  its final innings completes.

## Affected files

- `lib/models/match.dart`
- `lib/services/mock_match_repository.dart`
- `lib/screens/match_hub_screen.dart`
- `lib/screens/app_menu_screen.dart`
- Tests for repository lifecycle and the two new destinations.

## Implementation steps

1. Create this feature plan before implementation.
2. Add lifecycle-safe match copying and update mock status during scoring.
3. Add shared live/history list and read-only scorecard screens with loading,
   empty, error, pull-to-refresh, and score states.
4. Wire Live Matches and Results into the application menu.
5. Add focused tests and run analyzer, tests, and diff checks.
6. Record the actual result in the repository journal.

## Acceptance criteria

- Live Matches shows only live matches and opens a read-only scorecard.
- Results shows completed, abandoned, and no-result matches and opens their
  score summary.
- Empty and repository-error states are actionable and do not crash.
- Recording local mock deliveries changes scheduled to live, and completing
  the second innings changes live to completed.
- Existing scoring and navigation tests continue to pass.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`

## Risks and open decisions

- Supabase live updates remain polling/manual refresh until realtime delivery
  is added.
- The current score model exposes one active/last innings summary, so the
  initial historical card intentionally presents that summary rather than a
  full batting and bowling scorecard.
