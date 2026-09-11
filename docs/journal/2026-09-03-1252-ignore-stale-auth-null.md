# Keep OTP screen visible during startup auth events

- Date: 2026-09-03
- Plan: [stale auth event plan](../plans/2026-09-03-ignore-stale-auth-null.md)

## Description

Prevented a startup `null` auth event from replacing the active OTP screen
with the mobile-number screen.

## Content

- `AuthService` now ignores null auth-state events while an OTP challenge is
  active.
- Extended the authentication regression test to emit a delayed null event.

## Verification

- `git diff --check` — passed.
- `docker compose run --rm --no-deps flutter-web flutter analyze` — passed.
- `docker compose run --rm --no-deps flutter-web flutter test test/auth_service_test.dart` — passed; 5 tests.

## Notes

- OTP verification remains fully delegated to Supabase.
