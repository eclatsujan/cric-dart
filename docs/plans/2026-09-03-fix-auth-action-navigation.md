# Keep authentication routes mounted during actions

- Date: 2026-09-03
- Request: Stop Supabase OTP requests from returning to the mobile-number
  screen instead of opening the OTP screen.
- Scope: Auth action state transitions and regression coverage.
- Assumption: Screen-level loading indicators are responsible for send and
  verify operations; global loading is reserved for initial session restore.

## Implementation

1. Do not replace the authenticated shell with the startup loading scaffold
   during send/verify operations.
2. Keep stale null auth events ignored while an OTP request is in flight.
3. Verify analyzer, authentication tests, and diff checks.

## Risks

- Auth action failures must continue restoring `codeSent` or signed-out state
  through the existing error handling.
