# Fix OTP route reset during Supabase requests

- Date: 2026-09-03
- Plan: [auth action navigation plan](../plans/2026-09-03-fix-auth-action-navigation.md)

## Description

Fixed the login screen being restored after a successful Supabase OTP request
instead of navigating to the OTP screen.

## Content

- Kept global auth state unchanged while send and verify requests are running,
  allowing screen-local loading indicators to keep routes mounted.
- Continued ignoring stale null auth events during an active OTP request.
- Removed the now-unused global action loading helper.
- Rebuilt and restarted the Docker app.

## Verification

- `git diff --check` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test test/auth_service_test.dart test/widget_test.dart` — passed; 7 tests.
- `docker compose up --build -d` — completed successfully.

## Notes

- Supabase still validates the entered OTP and creates the session; this change
  only prevents a UI route lifecycle reset.
