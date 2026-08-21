# Complete live scoring rules

- Date: 2026-08-21
- Plan: [2026-08-21-complete-live-scoring-rules.md](../plans/2026-08-21-complete-live-scoring-rules.md)

## Description

Expanded the demo team data and completed the first live-scoring rule set for overs, bowler changes, striker rotation, extras, and dismissals.

## Content

- Added demo Auth identities, club memberships, players, and team memberships for 15 players per demo team.
- Added delivery extra and dismissal types, including wide, no-ball, bye, leg bye, LBW, caught, run out, stumped, and hit wicket.
- Enforced legal-ball counting, over/ball positioning, ten-wicket innings completion, same-bowler-over continuity, and no consecutive overs by the same bowler in both repositories and the database migration.
- Updated the scoring screen to change ends after odd running runs and at over completion, restrict the active bowler, and expose the new scoring actions.
- Added repository tests for consecutive-over validation, wides/no-balls, and LBW.

## Verification

- `flutter analyze` passed.
- `flutter test` passed: 12 tests.
- `git diff --check` passed.
- `supabase db lint --local` not run to completion: the local Postgres service is not running (`ECONNREFUSED 127.0.0.1:54322`).

## Notes

- Wide and no-ball buttons currently record the one-run penalty. The delivery model supports additional extra runs for future competition-specific controls.
