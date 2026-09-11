# Hide unavailable fixture action

- Date: 2026-09-11
- Status: Complete

## Request

Do not show the Create fixture action when the Fixtures screen cannot create a fixture.

## Scope

- Hide the floating action button while fixtures are loading, when loading fails, or when fewer than two teams are available.
- Preserve the existing create-fixture dialog and authorization behavior.

## Assumptions

- The action should remain available only when the screen has an active Club and at least two teams.

## Affected files

- `lib/screens/fixtures_screen.dart`

## Implementation steps

1. Make the floating action button conditional on the screen being ready for fixture creation.
2. Run formatting, analyzer/tests when available, and diff checks.
3. Record the completed change in the repository journal.

## Verification

- `dart format lib/screens/fixtures_screen.dart`
- `git diff --check`
- `flutter analyze` and focused tests when Flutter is available.

## Risks and open decisions

- None expected; hiding the action may reduce discoverability when a Club has only one team.
