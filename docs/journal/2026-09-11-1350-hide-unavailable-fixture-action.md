# Hide unavailable fixture action

- Date: 2026-09-11
- Plan: [hide unavailable fixture action](../plans/2026-09-11-hide-unavailable-fixture-action.md)

## Description

Hide the Create fixture action when the Fixtures screen cannot currently create a fixture.

## Content

- Updated [`FixturesScreen`](../../lib/screens/fixtures_screen.dart) to render the floating action button only after a successful load with an active Club and at least two teams.

## Verification

- `git diff --check` — passed.
- Dart/Flutter formatting and tests — not run because the host does not have Dart or Flutter installed.

## Notes

- The existing unrelated `pubspec.lock` modification was left untouched.
