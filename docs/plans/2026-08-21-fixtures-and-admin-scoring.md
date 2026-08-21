# Fixtures and admin scoring

- Date: 2026-08-21
- Request: Allow two teams to create a fixture/match and initially let the Club Admin score it.
- Scope: First Flutter and repository slice for fixture setup and simple delivery scoring.

## Assumptions

- A fixture belongs to one Club and must use two different teams from that Club.
- The initial scoring experience records runs, wickets, and legal balls for one innings; full striker/bowler selection and match squads remain follow-up work.
- Club Admin authorization is determined by the existing owner/admin role helper. Editors cannot create fixtures or score in this first slice.

## Affected files

- `lib/models/team.dart`
- `lib/models/match.dart`
- `lib/services/match_repository.dart`
- `lib/services/mock_match_repository.dart`
- `lib/services/supabase_match_repository.dart`
- `lib/screens/app_menu_screen.dart`
- `lib/screens/fixtures_screen.dart`
- `lib/screens/match_scoring_screen.dart`
- `lib/main.dart`
- `supabase/migrations/20260821133600_admin_fixture_and_scoring_policies.sql`
- `docs/features/fixtures-and-match-setup.md`
- `docs/features/live-scoring.md`

## Implementation steps

1. Add typed Team and Match models and a repository boundary for teams, fixtures, and scoring events.
2. Add mock and Supabase adapters with same-Club/two-distinct-team validation.
3. Add Fixtures navigation, fixture creation form, match list, and admin scoring screen.
4. Add a forward migration that validates team ownership and restricts fixture/scoring writes to Club Admins.
5. Update feature notes and verify Flutter plus static SQL checks.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`
- Local `supabase db lint` when Postgres is available.

## Risks and open decisions

- The first scorer UI uses an innings-level event entry model and does not yet capture striker, non-striker, bowler, extras, or wickets by dismissal kind.
- Existing production databases must apply the forward migration before the Supabase adapter is used.
