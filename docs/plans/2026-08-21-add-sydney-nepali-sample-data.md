# Add Sydney Nepali sample Club and Players

- Date: 2026-08-21
- Status: Complete

## Request

Create sample Club and Player data based on the current Nepali Sydney local cricket context for development testing.

## Scope

- Add one clearly synthetic Sydney Nepali community cricket Club to the mock repository.
- Add an 11-player sample squad with varied cricket roles.
- Keep the data suitable for a local limited-overs tournament demo.
- Document that the names are fictional and not an official tournament roster.

## Assumptions

- Public search results identify the community/tournament context but do not provide a verified complete player roster.
- No real person’s name, phone number, or private data will be added.
- This is mock development data only; Supabase seed data remains independent of auth users.

## Affected files

- `lib/services/mock_club_repository.dart`
- `docs/features/club-registration.md`
- `docs/features/teams-players-and-squads.md`
- `docs/journal/2026-08-21-<time>-add-sydney-nepali-sample-data.md`

## Implementation steps

1. Add a synthetic Sydney Nepali community Club and 11-player sample roster. Done.
2. Document the sample-data boundary and intended demo use. Done.
3. Run formatter, analyzer, tests, and web build. Done.
4. Record the actual change in the repository journal. Done.

## Acceptance criteria

- Mock mode opens with the synthetic Club available.
- The Club has 11 players covering batter, bowler, all-rounder, and wicketkeeper roles.
- No real contact details or claim of official tournament affiliation is included.
- Existing tests continue to pass.

## Risks and open decisions

- The sample roster is not suitable for production or official competition registration.
- Real Club and Player data should be entered by authorized users or imported from an approved source later.
