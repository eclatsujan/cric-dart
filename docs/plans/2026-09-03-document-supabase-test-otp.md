# Document Supabase static test OTP

- Date: 2026-09-03
- Request: Support static OTP codes for Supabase test phone numbers.
- Scope: Document provider configuration and preserve server-side verification.
- Classification: Documentation/client configuration only; no migration or
  seed change.

## Implementation

1. Document hosted Supabase test-phone configuration.
2. Document local Supabase `auth.sms.test_otp` configuration.
3. Explain that Flutter submits the static code to Supabase and never accepts
   it locally or bypasses session creation.

## Verification

- `git diff --check`

## Risks

- Test OTP mappings must remain local/test-only and must not be deployed to
  production.
