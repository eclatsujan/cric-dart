# Club registration approval

- Priority: P0
- Status: Planned
- Owner: Platform and Club Admin

## Request

When an authenticated user is not an approved Club Admin, provide a separate Club registration screen. After submission, show that the Club is pending approval and keep Club administration unavailable until approval.

## Goals

- Give normal users a dedicated, validated Club registration flow.
- Represent pending approval explicitly in mock and Supabase-backed modes.
- Keep pending Clubs visible to the applicant without granting Club access.

## Non-goals

- Building the Super Admin approval console.
- Adding invitations, payments, logo uploads, or notifications.
- Changing the existing Club Admin permissions model after approval.

## Requirements

- A user can open registration from the Clubs feature without being a Club Admin.
- Registration captures Club name and location.
- A successful submission has `pending` status and displays an approval-pending state.
- Pending Clubs do not open Club detail/admin content.
- Supabase RLS prevents pending Club data from being read by other users and prevents a client from submitting an active Club.

## Acceptance criteria

- The Clubs screen has a separate registration destination rather than an inline create dialog.
- The applicant sees a pending card after submitting and after refreshing.
- Tapping a pending card explains that approval is required instead of opening the Club dashboard.
- Existing active Club and player flows continue to work.
- Repository and widget tests cover pending registration and navigation behavior.

## Affected files

- `lib/models/club.dart`
- `lib/services/club_repository.dart`
- `lib/services/mock_club_repository.dart`
- `lib/services/supabase_club_repository.dart`
- `lib/screens/clubs_screen.dart`
- `lib/screens/club_registration_screen.dart`
- `supabase/migrations/20260821133000_initial_scoreboard_schema.sql`
- `test/club_repository_test.dart`

## Implementation steps

1. Add Club status to the domain model and repository adapters.
2. Add a dedicated registration screen and pending state to the Clubs screen.
3. Tighten Supabase insert/read authorization around pending Clubs.
4. Update tests and run analyzer/test verification.

## Verification

- `flutter analyze`
- `flutter test`

## Risks and open decisions

- Approval actions remain a follow-up owned by the Super Admin platform-management feature.
- Existing databases must apply the migration change before the Supabase adapter is deployed.
