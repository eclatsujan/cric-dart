# Mobile SMS authentication

- Priority: P0
- Status: In Progress
- Owner: Platform

## Goal

Allow a person to create and access an account using a verified mobile number.

## Requirements

- Normalize mobile numbers to E.164 before requesting verification.
- Use Supabase Auth SMS as the primary provider through an application authentication gateway.
- Keep fallback provider selection and credentials on trusted server infrastructure.
- Support resend cooldowns, attempt limits, expired codes, timeouts, sign-out, session restoration, and token refresh.
- Never generate, print, store, or validate production OTPs in the Flutter client.

## Acceptance criteria

- A valid code creates or restores one canonical user identity.
- Repeated requests are rate-limited and do not create duplicate accounts.
- SMS failure produces a retry-safe state and may use the configured server-side fallback.
- Offline users cannot request or verify SMS, but an existing valid cached session can start the app.

## Dependencies

[Authentication and runtime configuration](../core/authentication-and-runtime-configuration.md), Supabase Auth, trusted auth policy service.

## Implementation status

- Implemented typed `AuthGateway` boundary and `AuthService` state flow.
- Implemented deterministic mock mode for local/browser testing; the local verification code is `123456` and is not a production path.
- Implemented Supabase Auth SMS adapter using the configured Flutter SDK.
- Implemented runtime bootstrap through `AUTH_MODE`, `SUPABASE_URL`, and `SUPABASE_PUBLISHABLE_KEY` Dart defines.
- Implemented loading, validation, resend, verification errors, session observation, and sign-out UI behavior.
- Remaining: configure a Supabase project/SMS provider, add server-controlled fallback routing, and harden encrypted/session/config caching.
