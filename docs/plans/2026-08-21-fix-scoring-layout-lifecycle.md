# Fix scoring layout and lifecycle assertions

- Date: 2026-08-21
- Request: Fix the large RenderFlex bottom overflow and the recurring InheritedElement `_dependents.isEmpty` assertion.
- Scope: Live scoring screen layout, route/provider lifecycle, and a focused widget regression test.
- Assumptions: The reported error occurs when opening or using `MatchScoringScreen` from Fixtures, including with the larger seeded player lists.

## Implementation

1. Reproduce the scoring screen in a bounded widget test with the mock repositories and inspect layout exceptions.
2. Replace any flex layout that can receive unbounded height with bounded scrolling/column behavior appropriate for the screen.
3. Avoid retaining inherited-widget dependencies across route transitions and ensure async scoring loads cannot update disposed routes.
4. Add a regression test that pumps the scoring screen and opens the player selector without overflow or framework assertions.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`

## Risks

- The exact runtime stack trace is not included, so the focused test will target the scoring route and its dropdown overlays first.
