# Handle Supabase test OTP responses

- Date: 2026-09-03
- Request: Accept Supabase’s `200` test-OTP response containing
  `message_id: test-otp` and continue to the OTP screen.
- Scope: Supabase auth adapter request parsing and runtime wiring.
- Assumption: The submitted OTP must still be verified by Supabase through
  `verifyOTP`; the client never validates a static code.

## Implementation

1. Replace the SDK OTP-request call that incorrectly casts the test response
   with a shape-safe HTTP request in the Supabase adapter.
2. Preserve existing Supabase verification, session, and error handling.
3. Run analyzer, authentication tests, and diff checks.

## Risks

- The adapter must remain aligned with Supabase Auth’s `/auth/v1/otp` API and
  should be revisited when the SDK supports the test response shape directly.
