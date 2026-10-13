# Fix fixtures dialog controller lifecycle

- Date: 2026-09-03
- Status: Completed

## Request

Fix the `TextEditingController was used after being disposed` assertion from the venue field in `FixturesScreen`.

## Scope

- Keep the venue controller owned and disposed by the dialog widget that uses it.
- Return the entered fixture data from the dialog after it closes.
- Preserve the existing fixture creation behavior.

## Affected files

- `lib/screens/fixtures_screen.dart`
- `test/fixtures_screen_test.dart` (if a focused regression test can be added without introducing unrelated setup)

## Implementation steps

1. Replace the inline `StatefulBuilder` dialog and parent-owned controller with a stateful dialog component.
2. Return a typed fixture draft from the dialog and create the match from that result.
3. Add or update focused coverage for opening, canceling, and submitting the fixture dialog where practical.

## Verification

- `flutter analyze` — not run because Flutter is not installed on the host.
- `flutter test` — not run because Flutter is not installed on the host.
- `git diff --check` — passed.

## Risks

- Dialog dismissal animation must be allowed to complete before its controller is disposed; widget-owned disposal provides that lifecycle boundary.
