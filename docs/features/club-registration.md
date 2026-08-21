# Club registration

- Priority: P0
- Status: Implemented locally with approval-pending state; Super Admin approval is staged
- Owner: Platform and Club Admin

## Goal

Allow a verified normal user to register a Club and become its owner after approval.

## Requirements

- Club creation requires an authenticated, verified user and an online authorization check.
- Capture Club name, logo, location, timezone, contact details, and status.
- Keep the registration pending until platform approval, then make the creator the initial Club Admin/owner.
- Prevent duplicate or partially created Clubs through idempotency and server validation.
- Keep Club creation separate from SMS authentication; verification comes first.

## Acceptance criteria

- An unverified or offline user cannot create a Club.
- A successful submission creates a pending Club; approval creates the initial active membership atomically.
- The creator can invite additional users after creation.
- A user can create or belong to more than one Club.

## Current implementation

- Authenticated users can open Clubs from the application menu.
- Club registration validates name and location and is persisted as pending by the injected repository.
- Mock mode provides local Club data for Chrome development.
- Supabase mode uses the `clubs` table, restricts client inserts to pending status, and lets only the applicant read a pending Club.

## Development sample data

Mock mode includes a synthetic Sydney Nepali community Club for local testing. It is not an official tournament entry and contains no real player roster or contact data.

## Dependencies

[Mobile SMS authentication](mobile-sms-authentication.md), [Club membership and roles](club-membership-and-roles.md), Supabase RLS.
