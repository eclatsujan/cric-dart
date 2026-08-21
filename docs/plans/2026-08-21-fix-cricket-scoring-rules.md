# Fix cricket scoring rules and player display

- Date: 2026-08-21
- Request: Enforce over/wicket limits in fixtures and show the players involved in scoring.
- Scope: Match rules, score validation, scoring controls, and repository tests.

## Assumptions

- The current fixture uses the seeded Club T20 ruleset: 20 overs and 10 wickets.
- An 11-player innings ends after the tenth wicket; there is no eleventh wicket.
- The first scoring screen will show selected striker, non-striker, and bowler, while detailed dismissal/player replacement workflows remain staged.

## Affected files

- `lib/models/match.dart`
- `lib/services/match_repository.dart`
- `lib/services/mock_match_repository.dart`
- `lib/services/supabase_match_repository.dart`
- `lib/screens/match_scoring_screen.dart`
- `test/match_repository_test.dart`
- `docs/features/live-scoring.md`

## Implementation steps

1. Add ruleset limits and roster/player lookup to the match repository boundary.
2. Require selected striker, non-striker, and bowler when recording a delivery.
3. Block scoring beyond 20 overs or 10 wickets in both mock and Supabase adapters.
4. Display the active players and next-batter state in the scoring screen.
5. Add tests for the tenth-wicket and over-limit boundaries.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`

## Risks and open decisions

- Full dismissal semantics, striker rotation, extras, and replacement validation remain follow-up work.
