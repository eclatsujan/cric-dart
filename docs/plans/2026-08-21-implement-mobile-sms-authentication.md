# Implement mobile SMS authentication

- Date: 2026-08-21
- Status: Complete

## Request

Start building the first P0 feature: mobile SMS authentication for the Flutter app.

## Scope

- Replace client-side OTP generation and verification with an `AuthGateway` interface.
- Add a deterministic mock gateway for local/browser development.
- Add a Supabase Auth SMS gateway using `supabase_flutter` when runtime configuration is present.
- Keep Supabase URL and publishable key injected through runtime configuration; do not add secrets or provider fallback credentials to the app.
- Persist only safe local auth state/session behavior through the selected adapter and preserve logout/session restoration.
- Update UI state and tests for request, verify, resend, loading, and error paths.
- Do not implement Club registration or server-side fallback routing in this feature.

## Assumptions

- Mock mode is the default when Supabase configuration is absent, so local web testing remains deterministic.
- A future server-controlled config service can replace the current bootstrap configuration without changing the `AuthGateway` contract.
- Supabase Auth remains the canonical session issuer for the first integration.

## Affected files

- `pubspec.yaml` and `pubspec.lock`
- `lib/config/app_config.dart`
- `lib/services/auth_gateway.dart`
- `lib/services/mock_auth_gateway.dart`
- `lib/services/supabase_auth_gateway.dart`
- `lib/services/auth_service.dart`
- `lib/main.dart`
- `lib/screens/login_screen.dart`
- `lib/screens/otp_screen.dart`
- `test/auth_service_test.dart`
- `test/widget_test.dart`
- `docs/features/mobile-sms-authentication.md`
- `docs/journal/2026-08-21-<time>-implement-mobile-sms-authentication.md`

## Implementation steps

1. Add the Supabase Flutter dependency and inspect the installed API.
2. Add typed runtime configuration and gateway implementations.
3. Refactor `AuthService` and screens away from client-side OTP logic.
4. Add focused unit/widget coverage and update the stale smoke test.
5. Run formatter, analyzer, tests, and inspect the final diff.
6. Record actual changes in the repository journal.

Implementation completed. Supabase project configuration, server-side provider fallback, and production runtime configuration remain outside this first client integration.

## Acceptance criteria

- Production-capable mode never generates, logs, stores, or verifies OTPs in the client.
- Mock mode can complete a deterministic local login without SMS or network access.
- Supabase mode calls `signInWithOtp(phone: ...)` and `verifyOtp(type: sms, phone: ..., token: ...)`.
- Startup observes/restores the gateway session and logout clears it.
- Invalid input, provider errors, resend, and loading states are represented safely.
- `flutter analyze` and `flutter test` pass.

## Risks and open decisions

- Supabase phone provider and project settings must be configured outside the repository before real SMS can work.
- Server-controlled configuration, provider fallback, encrypted storage hardening, and rate-limit policy remain follow-up work.
