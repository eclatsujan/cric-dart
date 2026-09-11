# Fix OTP screen navigation reset

- Date: 2026-09-03
- Plan: [OTP navigation race plan](../plans/2026-09-03-fix-otp-navigation-race.md)

## Description

Prevented delayed Supabase session restoration from replacing an active OTP
flow with the mobile-number screen.

## Content

- Auth initialization now ignores stale restore results and errors once the
  service has moved out of its initial loading state.
- Added a regression test covering delayed restore after an OTP request.

## Verification

- `git diff --check` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test test/auth_service_test.dart` — passed; 5 tests.

## Notes

- Supabase remains responsible for validating the OTP and creating the real
  session; no local OTP bypass was added.
