# Complete live scoring rules

- Date: 2026-08-21
- Request: Seed larger team rosters and support cricket scoring rules for bowler rotation, striker changes, LBW, wides, and no-balls.
- Scope: Development seeds, scoring domain models/repositories, scoring screen controls, database validation, and automated tests.
- Assumptions: The current club limited-overs/T20 demo rules use six legal balls per over and a ten-wicket innings limit. Wide and no-ball actions use one penalty run; additional running/bat runs remain configurable through the action model.

## Affected files

- `supabase/seeds/01_demo_auth_users.sql`
- `supabase/seeds/03_demo_teams_and_players.sql`
- `supabase/migrations/20260821133700_live_scoring_rules.sql`
- `lib/models/match.dart`
- `lib/services/match_repository.dart`
- `lib/services/mock_match_repository.dart`
- `lib/services/supabase_match_repository.dart`
- `lib/screens/match_scoring_screen.dart`
- `test/match_repository_test.dart`
- `supabase/README.md`

## Implementation

1. Add deterministic demo Auth users and roster memberships so each demo team has a full 15-player squad.
2. Model delivery extras and dismissal kinds while retaining legal-ball and innings-limit invariants.
3. Validate delivery inputs, reject the same bowler for consecutive overs, and calculate over/ball positions using legal balls rather than delivery count.
4. Rotate striker/non-striker after odd completed running runs and at over changes; surface the next-bowler rule in the scoring UI.
5. Add scoring controls for LBW, wide, and no-ball and cover them with repository tests.
6. Document the migration and seed ordering.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`
- Static SQL review; run Supabase checks if local services are available.

## Risks and open decisions

- Competition-specific wide/no-ball running rules may differ; the first implementation keeps penalty runs explicit and supports additional runs through the delivery input model.
- The current UI scores the first innings only; this change does not add toss or second-innings flow.
