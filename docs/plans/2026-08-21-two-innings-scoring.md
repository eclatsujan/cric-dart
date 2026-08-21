# Two-innings scoring

- Date: 2026-08-21
- Request: Have each side bat once and bowl once.
- Scope: Match score state, mock and Supabase repositories, scoring UI, and tests.
- Assumption: The selected limited-overs/T20 ruleset uses two innings, with the second innings starting after the first reaches its over or wicket limit.

## Implementation

1. Store innings number and batting/fielding team IDs in `MatchScore`.
2. Add a repository operation to start the second innings only after the first completes.
3. Make Supabase scoring select the active innings and persist completion status.
4. Make the scoring screen load the correct batting and bowling rosters and expose a second-innings transition.
5. Test team reversal and scoring in innings two.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`

## Notes

- Match target/result calculation and toss selection remain separate follow-up features; this change establishes the two innings and team reversal.
