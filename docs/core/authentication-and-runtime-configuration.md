# Authentication and runtime configuration

## Authentication model

The mobile app uses a verified phone number as the primary identity. Supabase Auth SMS verification is the default provider, but the application depends on an `AuthenticationGateway` contract rather than directly on a Supabase SMS implementation.

```text
Flutter app
  -> AuthenticationGateway
  -> server auth policy / provider adapter
      -> Supabase Auth SMS (primary)
      -> configured SMS fallback provider (secondary)
```

Provider credentials, routing policy, rate limits, and fallback decisions stay on trusted server infrastructure. The Flutter client never receives a service-role key, SMS provider secret, or instruction to call a fallback vendor directly.

## Registration flow

1. The normal user enters a mobile number.
2. The app normalizes the number and requests an SMS challenge.
3. The server/provider sends the code. The app never generates, stores, prints, or validates a real OTP locally.
4. The user submits the code. Supabase Auth verifies it, or the server-selected fallback handles the request under the same application contract.
5. The app receives/restores a session and loads the user profile.
6. The verified user may create a Club, or accept an invitation to an existing Club.
7. The Club creator becomes the initial Club Admin/owner after server-side authorization.

Club creation is not a separate authentication mechanism. It is an authorized post-verification operation linked to the authenticated user.

## Failure and fallback policy

- Supabase SMS is the primary route while its health and delivery policy are healthy.
- A trusted server-side policy may route new challenges to a fallback provider when Supabase is unavailable, rate-limited, misconfigured, or failing delivery thresholds.
- Fallback providers must use the same normalized phone identity, challenge expiry, attempt limits, replay protection, audit correlation ID, and account-linking rules.
- Do not silently create duplicate accounts when providers change. The canonical identity is the verified phone number/user record, not the provider request ID.
- If provider status is uncertain after a timeout, show a retry-safe state and avoid sending repeated codes automatically.
- Record provider choice and delivery result as redacted operational metadata; never log OTPs, tokens, or full phone numbers.

## Offline behavior

Offline mode is a resilience feature, not an offline authentication bypass.

### Supported offline behavior

- Start the app using a locally cached, encrypted session snapshot and show its last-known authorization state.
- Read cached Club, fixture, roster, and scorecard data with freshness labels.
- Allow explicitly authorized scorer actions to be written to a local append-only queue.
- Assign each queued event a client event ID, local sequence, match revision, and created time for idempotent synchronization.
- Sync when connectivity returns, then reconcile server acknowledgements, rejected events, and conflicts.

### Not supported offline

- New SMS challenge requests or SMS code verification.
- New account creation without a network connection.
- Role elevation, Club creation, invitations, or other security-sensitive mutations that require current server authorization.
- Treating an expired/revoked session as valid because a cache exists.

If a cached session expires while offline, allow only clearly bounded local reads/queued work and require online reauthentication before publishing protected changes.

## Runtime configuration

The client should not be the source of truth for authentication providers, fallback selection, feature flags, rate limits, or security policy. Use a server-controlled, versioned configuration document.

The client may contain only the minimum bootstrap information needed to reach the configuration service. Public Supabase client values are not secrets, but they are still deployment configuration and must not be used as the authorization boundary.

For local Flutter development, keep values in the ignored `.env` template and pass them to Flutter explicitly because the app currently uses compile-time Dart defines rather than parsing `.env` automatically:

```bash
flutter run -d chrome \
  --dart-define=AUTH_MODE=supabase \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY"
```

The tracked [`.env.example`](../../.env.example) documents the safe variable names. Never add service-role keys, SMS provider credentials, signing keys, or populated local `.env` files to the repository.

### Supabase test phone numbers

For local or hosted Supabase testing, configure a test phone number with a
static OTP in Supabase Auth. Enter that OTP in the app normally. The Flutter
client passes it to Supabase `verifyOTP`, so Supabase still validates the code
and returns a real authenticated session. The client does not locally accept
or bypass OTP verification. Remove test mappings before production use.

Recommended configuration fields:

```text
config_version
issued_at
expires_at
min_supported_app_version
auth.primary_provider
auth.fallback_enabled
auth.challenge_expiry_seconds
auth.resend_cooldown_seconds
auth.max_attempts
offline.max_event_age
offline.sync_enabled
features.*
signature / integrity metadata
```

Never put provider secrets, service-role keys, signing private keys, or privileged URLs in this document or the Flutter binary.

## Cache and invalidation

1. On startup, load the last valid configuration from encrypted local storage so the app can render a safe offline state.
2. When online, request configuration using the cached version/ETag.
3. The server returns `304 Not Modified` when unchanged, or a newer signed configuration when changed.
4. Apply only a valid, non-expired configuration that is compatible with the app version.
5. If a critical setting changes, the server can publish a config-bust event through push/realtime, or the client can receive a `config_version` mismatch from any API response and refetch immediately.
6. If a push/realtime event is missed, the next foreground, network recovery, authentication, and sync event must perform a version check.
7. Retain the previous known-good configuration until the replacement is verified. Do not replace it with an empty or malformed response.

Config invalidation is a cache freshness mechanism, not a way for the client to override server authorization. Server-side policy remains authoritative even when a client is offline or stale.

## Security and implementation boundaries

- Keep Flutter dependent on typed interfaces such as `AuthenticationGateway`, `RuntimeConfigProvider`, and `SyncQueue`.
- Put Supabase SDK calls in an adapter/repository and provider routing in trusted server infrastructure.
- Use short-lived access tokens and the SDK-supported refresh/session mechanism; handle sign-out and revocation explicitly.
- Encrypt local session/configuration storage where the platform supports it and do not store raw OTPs.
- Scope all Club data by `club_id` and enforce membership/role checks with Supabase RLS or trusted server functions.
- Use idempotency keys for OTP requests, Club creation, invitations, and score-event synchronization.
- Test online, offline, provider timeout, provider fallback, stale config, invalid config, expired session, and revoked session states.

## Open implementation decisions

- Select the trusted server runtime for auth routing and configuration delivery.
- Select and contract the fallback SMS provider.
- Decide whether Supabase Auth remains the canonical session issuer when fallback delivery is used, or whether a server-side challenge broker is required.
- Choose encrypted storage and background sync mechanisms for each Flutter platform.
- Define the score-event conflict policy for simultaneous online/offline scorers.
