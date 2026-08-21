# Runtime configuration and provider fallback

- Priority: P1
- Status: Planned
- Owner: Platform

## Goal

Allow server operators to change provider routing and safe runtime policy without requiring a mobile release.

## Requirements

- Serve versioned, signed, expiry-aware runtime configuration.
- Keep provider credentials and privileged policy on trusted server infrastructure.
- Use Supabase SMS as the primary provider and a server-selected SMS fallback.
- Cache the last known-good configuration for offline startup.
- Refresh using version/ETag and support cache busting through push/realtime or response version mismatch.
- Retain the previous configuration if the replacement is invalid.

## Acceptance criteria

- Fallback routing can be changed without shipping a new Flutter binary.
- A stale or invalid client configuration cannot override server authorization.
- Missed invalidation events are recovered by foreground, reconnect, auth, and sync checks.
- No service-role key or SMS provider secret is present in the mobile app.

## Dependencies

[Mobile SMS authentication](mobile-sms-authentication.md), [Offline scoring and sync](offline-scoring-and-sync.md), Supabase/server runtime.
