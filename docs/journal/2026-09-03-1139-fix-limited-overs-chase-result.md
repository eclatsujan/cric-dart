# Fix limited-overs chase result handling

- Date: 2026-09-03
- Plan: [fix limited-overs chase result plan](../plans/2026-09-03-fix-limited-overs-chase-result.md)

## Description

Added target-aware completion and result reporting for the existing two-innings limited-overs scoring flow.

## Content

- Added target, multi-innings, result, innings-complete, and match-complete state to `MatchScore`.
- Set the second-innings target to first-innings total plus one in mock and Supabase scoring.
- Added immediate chase completion, win-by-wickets, win-by-runs, and tie derivation.
- Updated Supabase to mark the match completed when the limited-overs chase ends.
- Displayed the target and result in the scoring screen.
- Added repository regression tests for chase completion, defending wins, ties, and post-completion rejection.
- Multi-innings/Test rulesets do not receive a target; full four-innings Test sequencing remains follow-up work.

## Verification

- `git diff --check` — passed.
- `flutter analyze` — not run: Flutter is not installed in the workspace.
- `flutter test test/match_repository_test.dart` — not run: Flutter is not installed in the workspace.
- `flutter test` — not run: Flutter is not installed in the workspace.

## Notes

- Existing unrelated worktree changes were preserved.
