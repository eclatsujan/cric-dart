# Document Supabase static test OTP

- Date: 2026-09-03
- Plan: [static OTP plan](../plans/2026-09-03-document-supabase-test-otp.md)

## Description

Documented how Supabase test phone numbers use fixed OTP mappings while
keeping verification and session creation server-side.

## Content

- Added local Supabase `auth.sms.test_otp` configuration guidance.
- Added hosted Supabase Auth/Phone provider guidance.
- Clarified that Flutter submits the code to Supabase and never bypasses
  verification or stores the static code.

## Verification

- `git diff --check` — passed.

## Notes

- No migration, seed, or Flutter runtime code change was needed.
- Test mappings must remain local/test-only and be removed before production.
