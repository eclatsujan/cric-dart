# Support cross-Club fixtures

- Date: 2026-09-11
- Status: Complete

## Request

Allow a team manager to create a fixture against a team from another Club without managing both Clubs.

## Scope

- Load teams from active Clubs for fixture selection.
- Keep fixture authorization server-enforced: the creator must manage at least one participating team or be a Club Admin.
- Use the home team’s Club as the fixture’s owning Club for existing match storage and listing.
- Permit distinct teams from different Clubs in the database validation trigger.

## Assumptions

- Team names and active-team identities may be discoverable to authenticated users so Clubs can arrange fixtures.
- The manager may select either team as home; RLS remains the final authority.
- Existing match-specific squads, scoring, and ruleset behavior remain unchanged.

## Affected files

- `lib/services/match_repository.dart`
- `lib/services/mock_match_repository.dart`
- `lib/services/supabase_match_repository.dart`
- `lib/screens/fixtures_screen.dart`
- `docs/features/team-managed-fixtures.md`
- `supabase/migrations/20260911140000_cross_club_fixture_policies.sql`
- `supabase/README.md`

## Implementation steps

1. Make team and match listing support all active Clubs while retaining optional Club filtering.
2. Update the fixture dialog to identify each team’s Club and use the home team’s Club as the match owner.
3. Add a forward migration for cross-Club team visibility and validation.
4. Update documentation and verify formatting, static SQL, analyzer, and tests when available.
5. Record the completed change in the repository journal.

## Verification

- `git diff --check`
- `flutter analyze`
- `flutter test`
- Static review of the forward migration.

## Risks and open decisions

- Cross-Club fixture invitations/acceptance are not added; creation remains authorized by either participating team manager.
- Existing matches retain their current owning Club.
