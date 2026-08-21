# Fix Provider deactivation assertion

- Date: 2026-08-21
- Request: Fix `_dependents.isEmpty` assertion from Flutter framework lifecycle handling.
- Scope: OTP-to-authenticated navigation transition.

## Implementation

Defer the OTP route pop until after the authentication notification rebuild has completed, preventing the route and its Provider dependents from being deactivated in the same frame.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`
