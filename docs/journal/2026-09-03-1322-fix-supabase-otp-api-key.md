# Fix Supabase OTP API key header

- Date: 2026-09-03
- Plan: [OTP API key plan](../plans/2026-09-03-fix-supabase-otp-api-key.md)

## Description

Fixed the direct Supabase test-OTP request returning `No API key found in
request`.

## Content

- Injected the configured Supabase publishable key into the auth gateway.
- Sent it explicitly as the `apikey` header for `/auth/v1/otp`.
- Rebuilt and restarted the Docker web app.

## Verification

- `git diff --check` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test test/auth_service_test.dart` — passed; 5 tests.
- `docker compose up --build -d` — completed successfully.

## Notes

- The configured publishable key is used; no service-role key is required or
  exposed.
