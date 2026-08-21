# Persist authentication session

- Date: 2026-08-21
- Request: Prevent users from logging in on every app launch.
- Scope: Auth gateway contract, local/mock session persistence, startup restoration, sign-out cleanup, and tests.
- Assumption: Supabase Auth remains the source of truth in configured Supabase mode; the local mock mode needs an explicit persisted session for development.

## Implementation

1. Add an async session-restore method to the gateway abstraction.
2. Persist only the mock user ID and phone number with `SharedPreferences`; never persist OTPs or tokens.
3. Restore the gateway session before AuthService publishes the initial signed-in/signed-out state.
4. Clear the cached session on sign-out and test restoration/cleanup.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`

## Risks

- A cached local mock identity is development-only and must not be treated as a production authentication credential.
