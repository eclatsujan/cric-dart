# Fix inherited dependent lifecycle assertion

- Date: 2026-08-21
- Request: Fix the recurring Flutter `_dependents.isEmpty` assertion.
- Scope: Authenticated-shell transition and unnecessary AuthService widget dependencies.

## Implementation

- Make Home read AuthService without registering a rebuild dependency.
- Guard deferred OTP navigation so it only pops the currently active route.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`
