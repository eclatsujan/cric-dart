# Fix RenderFlex overflow

- Date: 2026-08-21
- Request: Fix the `RenderFlex overflowed by 99105 pixels on the bottom` Flutter layout error.
- Scope: Make fixed-height shared screens scroll-safe on short, narrow, and keyboard-resized viewports.

## Affected files

- `lib/screens/home_screen.dart`
- `lib/screens/login_screen.dart`
- `lib/screens/otp_screen.dart`
- `lib/screens/placeholder_screen.dart`

## Implementation

Wrap the fixed vertical content in `SingleChildScrollView` while preserving form validation, spacing, and existing navigation behavior.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`
