# Fix scoring route overflow and lifecycle failure

- Date: 2026-08-21
- Request: Resolve the recurring 99,105-pixel RenderFlex bottom overflow and `InheritedElement._dependents.isEmpty` assertion.
- Scope: Reproduce the authenticated Fixtures-to-scoring navigation path at compact and desktop-like viewports, then fix only the offending widget lifecycle/layout behavior.
- Assumptions: The runtime failure is triggered by the app route flow rather than the isolated scoring widget test, and no schema or seed change is required.

## Affected files

- `lib/screens/app_menu_screen.dart`
- `lib/screens/fixtures_screen.dart`
- `lib/screens/match_scoring_screen.dart`
- `test/match_scoring_screen_test.dart`

## Implementation

1. Inspect the existing destination construction and scoring route layout.
2. Add a regression test that enters the authenticated shell, opens Fixtures, and opens a match at a compact viewport.
3. Correct any unbounded/frequently recreated widget subtree found by the regression test.
4. Run analyzer, focused tests, full tests, and diff checks.

## Implementation notes

- The reproduced overflow was in `NavigationRail` at a compact 800×420 viewport, not in the scoring list or player dropdown.
- Compact-height layouts now use the bottom navigation shell; the bottom destinations expose Fixtures directly so the route remains reachable.

## Verification

- `flutter analyze`
- `flutter test test/match_scoring_screen_test.dart test/widget_test.dart`
- `flutter test`
- `git diff --check`

## Risks and open decisions

- The exact device dimensions and complete runtime stack trace were not supplied; the test will cover representative compact and desktop-like constraints.
