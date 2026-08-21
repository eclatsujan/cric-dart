# Persist authentication session

- Date: 2026-08-21
- Plan: [2026-08-21-persist-auth-session.md](../plans/2026-08-21-persist-auth-session.md)

## Description

Added startup session restoration so users do not repeat OTP login on every local app launch.

## Content

- Added `restoreSession()` to the auth gateway contract.
- Supabase mode continues to use the Supabase Auth session as the source of truth.
- Mock/local mode persists only the demo user ID and phone number with `SharedPreferences`.
- Sign-out removes the cached local session.
- Added async initialization disposal protection and restoration/cleanup tests.

## Verification

- `flutter analyze` passed.
- `flutter test` passed: 15 tests.
- `git diff --check` passed.

## Notes

- No OTP, access token, refresh token, password, or service credential is cached.
