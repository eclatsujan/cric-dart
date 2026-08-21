# Implement mobile SMS authentication

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-implement-mobile-sms-authentication.md)

## Description

Started the first P0 product feature by replacing the demo client-side OTP flow with a provider-independent authentication boundary and Supabase SMS integration.

## Content

- Added `supabase_flutter` and generated platform plugin registrations.
- Added runtime `AppConfig` with mock-default and explicit Supabase mode.
- Added `AuthGateway`, `MockAuthGateway`, and `SupabaseAuthGateway`.
- Refactored `AuthService` to handle normalized phone numbers, loading/error states, OTP request/verification/resend, auth-state observation, and sign-out.
- Removed client-side OTP generation, logging, and verification from `auth_service.dart`.
- Updated login and OTP screens for international phone validation and gateway errors.
- Replaced the stale counter widget test and added focused authentication unit tests.
- Updated the mobile SMS feature document with implementation status and remaining production work.

## Verification

- `dart format lib test` passed.
- `flutter analyze` passed with no issues.
- `flutter test` passed: all tests passed.
- `flutter build web` passed, including the Web compilation/Wasm dry run.
- Searched the app for the removed generated-OTP/debug path; no matches remain.

## Notes

- Mock mode is the default for local/browser development and uses deterministic code `123456` only in the mock adapter.
- Real SMS requires Supabase phone authentication and SMS provider configuration outside the repository.
- Server-controlled fallback routing, server runtime configuration, encrypted local cache hardening, and Club registration are follow-up features.
