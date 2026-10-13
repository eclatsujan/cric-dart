# Fix fixtures dialog controller lifecycle

- Date: 2026-09-03
- Plan: [Fix fixtures dialog controller lifecycle](../plans/2026-09-03-fix-fixtures-controller-lifecycle.md)

## Description

Fixed the Flutter assertion caused by disposing the fixtures venue controller before the dialog route had fully completed dismissal.

## Content

- Replaced the inline fixtures dialog with a stateful `_CreateFixtureDialog`.
- Moved the venue `TextEditingController` and form state into the dialog widget.
- Added a typed `_FixtureDraft` result so fixture creation reads submitted values after the dialog closes.
- Excluded the unrelated existing `pubspec.lock` modification from this change.

## Verification

- `git diff --check` — passed.
- `flutter analyze` / `flutter test` — not run because Flutter is not installed on the host.

## Notes

- The controller is now disposed by the dialog state in `dispose()`, after the `TextFormField` leaves the tree.
