# Fix OTP navigation reset

- Date: 2026-09-03
- Request: Keep the OTP screen visible after requesting a Supabase test OTP.
- Scope: Auth session restoration lifecycle and regression coverage.
- Assumption: A user action that moves auth state out of `loading` owns the
  current flow and must not be overwritten by the initial restore completion.

## Implementation

1. Ignore stale restore results and errors after OTP flow state has started.
2. Add a regression test for a delayed restore followed by OTP request.
3. Run analyzer, tests, and diff checks.

## Risks

- Session restoration remains authoritative while the service is still in its
  initial loading state; only later stale results are ignored.
