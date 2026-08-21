# Fix Provider deactivation assertion

- Date: 2026-08-21
- Plan: [fix-provider-deactivation-assertion.md](../plans/2026-08-21-fix-provider-deactivation-assertion.md)

## Description

Fixed the Flutter `_dependents.isEmpty` assertion during OTP verification and transition to the authenticated shell.

## Content

- Deferred the OTP route pop with a post-frame callback after `AuthService` changes state.
- Added a mounted check before removing the route.

## Verification

- `flutter analyze` — passed.
- `flutter test` — passed; all 9 tests passed.
- `git diff --check` — passed.

## Notes

- The fix targets the observed Provider/inherited-widget deactivation race during authentication navigation.
