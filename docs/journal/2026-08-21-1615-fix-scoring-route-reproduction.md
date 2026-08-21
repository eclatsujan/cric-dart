# Fix compact scoring route overflow

- Date: 2026-08-21
- Plan: [2026-08-21-fix-scoring-route-reproduction.md](../plans/2026-08-21-fix-scoring-route-reproduction.md)

## Description

Resolved the compact-viewport `RenderFlex` overflow that occurred in the authenticated Fixtures-to-scoring flow.

## Content

- Changed the app shell to use bottom navigation below a tall desktop viewport threshold, avoiding an overfull `NavigationRail`.
- Exposed Fixtures as a compact bottom-navigation destination.
- Added a widget regression test covering authenticated navigation from Fixtures into scoring at 800×420.

## Verification

- `flutter analyze` — passed.
- `flutter test test/match_scoring_screen_test.dart` — passed; 2 tests.
- `flutter test` — passed; 16 tests.
- `git diff --check` — passed.

## Notes

- The reported 99,105-pixel overflow was reproduced as a 28-pixel `NavigationRail` overflow at the compact test viewport; the framework assertion did not recur after the shell fix.
