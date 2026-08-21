# Implement role-aware navigation and menus

- Date: 2026-08-21
- Status: Complete

## Request

Implement the application menu structure for audience, authenticated users, Club roles, and Super Admin.

## Scope

- Add a documented navigation feature specification.
- Replace the placeholder Home screen actions with a responsive app shell.
- Provide role-aware menu definitions for the current app-facing roles.
- Keep unavailable backend features as explicit placeholder destinations until their feature services exist.
- Preserve the existing authentication and logout flow.

## Assumptions

- The current app does not yet load Club membership or platform roles from Supabase.
- The current authenticated mock user is treated as a normal user with access to global menus.
- Navigation destinations can initially display a clear “coming soon” state rather than pretending that unfinished features are complete.

## Affected files

- `docs/features/navigation-and-menus.md`
- `lib/screens/home_screen.dart`
- `lib/screens/app_menu_screen.dart`
- `lib/screens/placeholder_screen.dart`
- `test/widget_test.dart`
- `docs/journal/2026-08-21-<time>-implement-navigation-and-menus.md`

## Implementation steps

1. Define menu visibility, role scopes, and responsive navigation in the feature document. Done.
2. Add typed menu items and a responsive navigation shell for the current authenticated experience. Done.
3. Add placeholder destination screens for menu entries whose domain features are not implemented yet. Done.
4. Verify widget tests, analyzer, and web build. Done.
5. Record the actual change in the repository journal. Done.

## Acceptance criteria

- An authenticated user can access Home, Matches, Clubs, Notifications, Profile, Settings, Help, and logout.
- Desktop/web shows a navigation rail; narrow screens show bottom navigation plus a More menu.
- Menu entries have stable labels and icons and do not expose Super Admin or Club administration items to the current normal user.
- Unimplemented destinations identify themselves as unavailable rather than silently doing nothing.

## Risks and open decisions

- Real role and Club context must later come from server-authorized membership data; this change must not infer elevated roles from the client.
- A future Club switcher can be inserted into the shell once memberships are available.
