# Cross-browser live score sync

- Date: 2026-10-13
- Status: Completed

## Request

Ensure a score recorded in one Chrome instance is visible in another Chrome
instance using the same account without requiring navigation or a manual
refresh.

## Scope

- Add a repository-level score-change stream for active match views.
- Implement Supabase Postgres Changes subscriptions for match and innings
  updates, with the existing polling as a recovery fallback.
- Keep mock mode deterministic and preserve the existing repository boundary.
- Enable the required Supabase tables for Realtime through a forward migration.

## Assumptions

- Both browser instances are connected to the same Supabase project and use
  the same authenticated account.
- The viewer has the existing RLS permission to read the match and innings.
- Realtime delivery is an optimization for prompt refresh; reads remain the
  source of truth.

## Affected files

- `lib/services/match_repository.dart`
- `lib/services/supabase_match_repository.dart`
- `lib/services/mock_match_repository.dart`
- `lib/screens/match_hub_screen.dart`
- `supabase/migrations/20261013120000_enable_live_score_realtime.sql`
- Focused tests and repository journal.

## Implementation steps

1. Add a `watchMatchChanges` repository contract.
2. Add Supabase channel subscriptions for match status and innings score rows,
   and clean them up when the stream is cancelled.
3. Notify mock subscribers after score or lifecycle mutations.
4. Keep Supabase match lifecycle status aligned with the mock on first scoring.
5. Refresh live lists and scorecards on realtime events while retaining the
   five-second polling fallback.
6. Add the migration and verify analyzer, tests, and SQL/static diff checks.

## Acceptance criteria

- A second browser viewing a live match refreshes after a score update from the
  first browser.
- Completed matches leave the live list after the match status update.
- Closing a scorecard/list does not leave active subscriptions behind.
- Existing mock scoring and read-only viewing behavior remains unchanged.

## Risks and open decisions

- Realtime must be enabled in the deployed Supabase project by applying the
  migration; the client cannot enable it itself.
- Polling remains as a fallback for missed events or temporarily disconnected
  channels.

## Completion notes

- Implemented the repository stream, Supabase channels, mock notifications,
  lifecycle update, and screen cleanup.
- `git diff --check` passed for all files changed by this plan.
- Flutter/Dart/psql verification was not run because those executables are not
  installed in the current environment; the worktree also has unrelated
  unresolved conflicts in `lib/screens/fixtures_screen.dart` and `pubspec.lock`.
