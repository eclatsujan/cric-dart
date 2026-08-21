# Super Admin platform management

- Priority: P0
- Status: Planned
- Owner: Super Admin

## Goal

Give Super Admin platform-wide operational control without expanding Club Admin permissions.

## Requirements

- Manage users, Clubs, Club status, moderation, support actions, and platform configuration.
- Review auth/provider health, delivery failures, sync failures, and audit events.
- Suspend or restore Clubs/users with reason and audit trail.
- Manage feature availability and minimum supported app version through runtime configuration.
- Keep privileged operations server-side and separately authorized.

## Acceptance criteria

- Super Admin can manage all Clubs and platform settings.
- Club Admin cannot access another Club’s private records or platform configuration.
- Sensitive actions require explicit confirmation and are auditable.

## Dependencies

[Club membership and roles](club-membership-and-roles.md), [Runtime configuration and provider fallback](runtime-config-and-provider-fallback.md), Supabase RLS/server functions.
