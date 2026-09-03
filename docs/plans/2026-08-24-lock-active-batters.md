# Lock active batters during live scoring

- Date: 2026-08-24
- Status: Complete
- Request: Allow active batters to change only when play changes their ends, a wicket falls, or a batter retires; prompt the scorer for the incoming batter when a wicket is recorded.
- Scope: The Flutter live-scoring screen and focused widget tests.
- Assumptions: The current scoring model identifies the striker as the dismissed/retiring batter. This change does not add non-striker run-out persistence or a retired-batter return workflow.

## Affected files

- `lib/screens/match_scoring_screen.dart`
- `test/match_scoring_screen_test.dart`

## Implementation

1. Replace editable striker and non-striker dropdowns with read-only active-batter fields while retaining the legal automatic end swap after odd runs and completed overs.
2. Prompt for an eligible incoming batter before recording a non-final wicket.
3. Add a retirement action that prompts for an incoming batter without increasing the wicket total.
4. Keep departed and dismissed batters out of the incoming-batter choices for the remainder of the current UI session.
5. Add widget coverage for locked batter fields, the wicket prompt, and retirement replacement behavior.

## Verification

- `flutter test test/match_scoring_screen_test.dart`
- `flutter analyze`
- `git diff --check`

## Risks and open decisions

- The repository does not persist the active batter pair or the identity of a dismissed non-striker, so restoring an in-progress innings and non-striker run-outs need a later event-model change.
- Retired-hurt batters are treated as unavailable for the rest of the current scoring-screen session; resuming an innings after retirement is not included.
