# Fix limited-overs chase result handling

- Request: End a limited-overs match when the second team passes the first-innings score, and report the correct result.
- Scope: Match score model, mock and Supabase repositories, scoring screen, and repository tests.
- Assumptions: The current two-innings workflow represents one innings per team for limited-overs matches. Multi-innings/Test rulesets are not converted into a target chase by this change.

## Affected files

- `lib/models/match.dart`
- `lib/services/mock_match_repository.dart`
- `lib/services/supabase_match_repository.dart`
- `lib/screens/match_scoring_screen.dart`
- `test/match_repository_test.dart`

## Implementation steps

1. Add target and result state to `MatchScore`, including completion when a chase reaches its target.
2. Store the first-innings total as the second-innings target in both repositories.
3. Stop recording deliveries once the target is reached, mark the second innings and match complete, and support win-by-wickets, win-by-runs, and tie outcomes.
4. Display the target and final result in the scoring screen.
5. Add regression tests for target reach, attempts after completion, a score below target, and a tie.

## Verification

- `flutter analyze`
- `flutter test test/match_repository_test.dart`
- `flutter test`

## Risks and open decisions

- The existing schema has `target_runs` but no match-result column; result state will remain derived from innings scores for now.
- Full Test cricket sequencing (four innings, follow-on, declarations, and draws) remains outside this fix.
