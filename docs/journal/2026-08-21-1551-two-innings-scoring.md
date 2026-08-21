# Two-innings scoring

- Date: 2026-08-21
- Plan: [2026-08-21-two-innings-scoring.md](../plans/2026-08-21-two-innings-scoring.md)

## Description

Updated limited-overs scoring so both teams receive one batting innings and one bowling innings.

## Content

- Added innings number, batting team, and fielding team to `MatchScore`.
- Added `startNextInnings` to the repository contract and both mock/Supabase implementations.
- Made Supabase select the active innings and mark an innings completed at the over or wicket limit.
- Updated the scoring screen to load the correct team rosters and offer a second-innings transition after innings one.
- Added a test that completes innings one, reverses the teams, and records innings-two scoring.

## Verification

- `flutter analyze` passed.
- `flutter test` passed: 17 tests.
- `git diff --check` passed.

## Notes

- Toss, target, match result, and chase-specific early completion are not included in this change.
