# Fix Supabase test OTP response handling

- Date: 2026-09-03
- Plan: [test OTP response plan](../plans/2026-09-03-fix-supabase-test-otp-response.md)

## Description

Fixed the Supabase test-phone OTP request path crashing when the Auth service
returns a successful JSON response containing `message_id: test-otp`.

## Content

- Updated the Supabase auth adapter to post directly to `/auth/v1/otp` and
  accept successful JSON responses safely.
- Kept OTP verification on the Supabase SDK `verifyOTP` path, preserving real
  session creation and server-side validation.
- Wired the adapter with the configured Supabase URL.

## Verification

- `git diff --check` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test test/auth_service_test.dart` — passed; 5 tests.

## Notes

- No OTP or credential was added to source code.
- Rebuild the Docker container before testing the new adapter.
