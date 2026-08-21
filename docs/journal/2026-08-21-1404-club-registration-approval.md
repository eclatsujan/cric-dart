# Add Club registration approval flow

- Date: 2026-08-21
- Plan: [club-registration-approval.md](../features/club-registration-approval.md)

## Description

Added a separate Club registration experience for users without approved Club Admin access. Submitted Clubs remain pending until a later approval workflow.

## Content

- Added `ClubStatus` and pending status mapping to domain and repository adapters.
- Added the dedicated `ClubRegistrationScreen` and pending-only Club cards.
- Changed mock and Supabase submissions to create pending Clubs.
- Tightened Supabase policies so pending Clubs are applicant-visible and cannot be inserted as active by the client.
- Updated Club registration documentation and repository coverage.

## Verification

- `flutter analyze` — passed.
- `flutter test` — passed; all tests passed.
- `git diff --check` — passed.

## Notes

- The Super Admin approval console and approval mutation remain follow-up work.
