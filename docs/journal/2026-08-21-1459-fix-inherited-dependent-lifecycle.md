# Fix inherited dependent lifecycle assertion

- Plan: [2026-08-21-fix-inherited-dependent-lifecycle.md](../plans/2026-08-21-fix-inherited-dependent-lifecycle.md)
- Description: Reduced inherited-widget dependencies during the authenticated-shell transition and made OTP completion remove only its active route.
- Actual changes:
  - `HomeContent` now reads `AuthService` without registering a rebuild dependency.
  - Deferred OTP navigation checks that the OTP route is still current before popping it.
- Verification:
  - `flutter analyze` passed.
  - `flutter test` passed: 9 tests.
  - `git diff --check` passed.
