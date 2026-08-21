# Implement Clubs and Players

- Date: 2026-08-21
- Status: Complete

## Request

Implement Club and Player management from the application menu.

## Scope

- Add typed Club and Player domain models.
- Add a repository boundary with a complete local mock implementation.
- Add a Supabase adapter for Club reads/creation and Club-scoped Player reads.
- Add Club list, Club creation, Club detail, Player list, and Player creation screens.
- Connect the Clubs and Players menu destinations to the new screens.
- Preserve server-side authorization and keep local mock data suitable for Chrome development.

## Assumptions

- The current local development mode is mock authentication, so the mock repository is the primary verification path.
- Existing Supabase schema is the source of truth; remote migrations may still need to be applied before Supabase data operations are used.
- A Player is rostered to a Club independently from match selection; match squads remain a later feature.
- Club creation is available to the verified authenticated user through the repository boundary; server policy remains authoritative.

## Affected files

- `docs/features/club-registration.md`
- `docs/features/teams-players-and-squads.md`
- `lib/models/club.dart`
- `lib/services/club_repository.dart`
- `lib/services/mock_club_repository.dart`
- `lib/services/supabase_club_repository.dart`
- `lib/screens/clubs_screen.dart`
- `lib/screens/club_detail_screen.dart`
- `lib/screens/players_screen.dart`
- `lib/screens/app_menu_screen.dart`
- `lib/main.dart`
- `lib/services/auth_service.dart`
- `test/club_repository_test.dart`
- `test/widget_test.dart`
- `docs/journal/2026-08-21-<time>-implement-clubs-and-players.md`

## Implementation steps

1. Define the Club/Player model and repository contract. Done.
2. Implement mock and Supabase repository adapters. Done.
3. Build Club and Player screens with validation and loading/error states. Done.
4. Connect repositories and menu destinations at the composition root. Done.
5. Verify analyzer, tests, and web build. Done.
6. Record the actual change in the repository journal. Done.

## Acceptance criteria

- An authenticated user can view Clubs in mock mode.
- The user can create a Club with name and location.
- A Club detail screen displays its Players.
- The user can add a Player with a cricket role.
- Player data is scoped to the selected Club in the application boundary.
- Supabase calls remain isolated in the repository adapter.
- Invalid empty Club and Player names are rejected in the UI.

## Risks and open decisions

- Remote Supabase use depends on the existing migration being applied and RLS policies being active.
- Club membership role enforcement for editing Players must be validated against the remote policies; client visibility is not authorization.
- Team assignment and match squad selection remain separate follow-up work.
