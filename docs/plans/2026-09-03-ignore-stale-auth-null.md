# Ignore stale null auth events during OTP

- Date: 2026-09-03
- Request: Prevent the mobile-number screen from replacing the OTP screen.
- Scope: Auth state event handling and regression coverage.
- Assumption: A null auth event during `codeSent` is the startup event, not a
  user-requested logout.

## Implementation

1. Ignore null auth events while an OTP challenge is active.
2. Verify analyzer, authentication tests, and diff checks.

## Risks

- Explicit logout remains effective because logout is only expected after an
  authenticated session, not during an OTP challenge.
