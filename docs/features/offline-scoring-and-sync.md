# Offline scoring and synchronization

- Priority: P1
- Status: Planned
- Owner: Club Editor and authorized scorer

## Goal

Allow authorized scorers to continue safe scoring when connectivity is interrupted.

## Requirements

- Cache permitted match setup, roster, and recent score state with freshness metadata.
- Store offline scoring actions in an append-only local queue.
- Give every event a client ID, local sequence, match revision, and created time.
- Retry idempotently when connectivity returns.
- Show pending, synced, rejected, and conflict states.
- Require online authorization for Club creation, role changes, invitations, and SMS verification.

## Acceptance criteria

- A scorer can record allowed events offline and see that they are pending.
- Reconnection does not duplicate accepted events.
- A server revision conflict is surfaced for review rather than silently overwritten.
- Expired/revoked sessions cannot publish protected changes while offline.

## Dependencies

[Live scoring](live-scoring.md), [Mobile SMS authentication](mobile-sms-authentication.md), runtime configuration.
