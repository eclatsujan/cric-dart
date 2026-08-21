# Club registration

- Priority: P0
- Status: Planned
- Owner: Platform and Club Admin

## Goal

Allow a verified normal user to create and own a Club.

## Requirements

- Club creation requires an authenticated, verified user and an online authorization check.
- Capture Club name, logo, location, timezone, contact details, and status.
- Make the creator the initial Club Admin/owner.
- Prevent duplicate or partially created Clubs through idempotency and server validation.
- Keep Club creation separate from SMS authentication; verification comes first.

## Acceptance criteria

- An unverified or offline user cannot create a Club.
- A successful creation creates the Club and initial membership atomically.
- The creator can invite additional users after creation.
- A user can create or belong to more than one Club.

## Dependencies

[Mobile SMS authentication](mobile-sms-authentication.md), [Club membership and roles](club-membership-and-roles.md), Supabase RLS.
