# Fix Supabase OTP API key header

- Date: 2026-09-03
- Request: Fix `No API key found in request` after the test OTP adapter change.
- Scope: Inject the configured publishable key into the Supabase auth adapter.
- Assumption: The publishable/anon key is safe for client-side use; no service
  role key is introduced.

## Implementation

1. Pass the configured publishable key to `SupabaseAuthGateway`.
2. Include it as the `apikey` header on the `/auth/v1/otp` request.
3. Verify analyzer, authentication tests, and diff checks.

## Risks

- A missing or invalid publishable key will remain a configuration error and
  must not be silently replaced with a privileged credential.
