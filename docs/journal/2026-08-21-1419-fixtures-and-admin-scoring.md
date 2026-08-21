# Add fixtures and admin scoring

- Date: 2026-08-21
- Plan: [fixtures-and-admin-scoring.md](../plans/2026-08-21-fixtures-and-admin-scoring.md)

## Description

Added the first fixture workflow: Club Admins can create a match between two teams in the same Club and record initial score events.

## Content

- Added typed Team, Match, MatchScore, and MatchRepository contracts.
- Added mock and Supabase repositories for team listing, fixture creation, score reads, and delivery recording.
- Added Fixtures navigation, two-team fixture creation, fixture listing, and admin scoring screens.
- Added a forward migration validating same-Club/different-team matches and restricting fixture and scoring writes to Club Admins.
- Added owner and active admin-membership checks to the Club repository boundary used by the fixture UI.
- Added repository tests for fixture validation and score accumulation.
- Updated fixture and live-scoring feature documentation.

## Verification

- `flutter analyze` — passed.
- `flutter test` — passed; all 8 tests passed.
- `git diff --check` — passed.
- Local Supabase lint — not run successfully because Postgres was unavailable at `127.0.0.1:54322`.

## Notes

- The initial scoring screen records legal-ball runs and wickets using placeholder roster players in Supabase. Detailed striker, bowler, extras, dismissal, squad, and correction workflows remain follow-up work.
