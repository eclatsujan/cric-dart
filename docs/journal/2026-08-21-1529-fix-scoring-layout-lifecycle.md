# Fix scoring layout and lifecycle assertions

- Date: 2026-08-21
- Plan: [2026-08-21-fix-scoring-layout-lifecycle.md](../plans/2026-08-21-fix-scoring-layout-lifecycle.md)

## Description

Hardened the live scoring player selectors against large roster lists and added a regression test for the scoring route and dropdown overlay.

## Content

- Made player dropdowns use the available width and capped their popup height at 320 px so they remain bounded inside the scoring route.
- Added a widget test that pumps `MatchScoringScreen`, scrolls to the player selector, opens it, and checks for layout/framework exceptions.

## Verification

- `flutter analyze` passed.
- `flutter test` passed: 13 tests.
- `git diff --check` passed.

## Notes

- The reported Flutter assertion is an `InheritedElement.debugDeactivated` assertion. The focused test did not reproduce it after the bounded dropdown change; if it persists in the running app, the complete stack trace and the exact interaction are needed for a narrower lifecycle fix.
