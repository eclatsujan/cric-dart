# Fix cricket scoring rules and player display

- Date: 2026-08-21
- Plan: [fix-cricket-scoring-rules.md](../plans/2026-08-21-fix-cricket-scoring-rules.md)

## Description

Corrected innings boundaries and made the active players visible during fixture scoring.

## Content

- Added ruleset-aware maximum overs and wickets to `MatchScore`.
- Blocked scoring after 10 wickets or the configured over limit; the seeded T20 innings ends at 20 overs or 10 wickets.
- Added team-player lookup to mock and Supabase match repositories.
- Required and displayed striker, non-striker, and bowler selections.
- Added next-batter selection behavior after a wicket.
- Added tests proving an eleventh wicket is rejected.

## Verification

- `flutter analyze` — passed.
- `flutter test` — passed; all 9 tests passed.
- `git diff --check` — passed.

## Notes

- Detailed dismissal types, extras, striker rotation, and complete squad replacement rules remain follow-up work.
