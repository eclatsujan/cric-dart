# Lock active batters during live scoring

- Date: 2026-08-24
- Plan: [lock active batters plan](../plans/2026-08-24-lock-active-batters.md)

## Description

Prevent scorers from manually replacing an active batter during ordinary play and require an explicit incoming-batter choice after a wicket or retirement.

## Content

- Replaced the editable striker and non-striker dropdowns in `lib/screens/match_scoring_screen.dart` with read-only active-batter fields while preserving automatic end changes for runs and completed overs.
- Added incoming-batter dialogs for wicket dismissal actions and a confirmation dialog for the final wicket, when no incoming batter is required.
- Added a retired-hurt action that changes the striker through the same incoming-batter workflow without incrementing the wicket total.
- Kept departed batters out of later incoming-batter choices during the current scoring-screen session.
- Added widget coverage in `test/match_scoring_screen_test.dart` for locked batter fields, wicket replacement, and retired-hurt replacement.

## Verification

- `flutter test test/match_scoring_screen_test.dart` — passed all 5 tests.
- `flutter analyze` — passed with no issues.
- `git diff --check` — passed.

## Notes

- The active pair and dismissed non-striker identity are not yet persisted by the repository event model; non-striker run-outs and restoring an in-progress active pair remain follow-up work.
- The test file already contained an unrelated fixture-dialog regression test before this change; it was preserved and is not part of this journaled scope.
