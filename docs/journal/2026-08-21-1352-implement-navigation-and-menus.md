# Implement role-aware navigation and menus

- Date: 2026-08-21
- Plan: [Implement navigation and menus](../plans/2026-08-21-implement-navigation-and-menus.md)

## Description

Added the first application navigation shell and documented the complete menu model for public users, normal users, Club roles, and Super Admin.

## Content

- Added the [navigation and menus feature specification](../features/navigation-and-menus.md).
- Added a responsive `AppMenuScreen` with a desktop navigation rail and mobile bottom navigation.
- Added global menu destinations for Home, matches, fixtures, results, Clubs, notifications, search, profile, settings, and support.
- Added a More menu containing secondary destinations and sign out.
- Added an explicit placeholder screen for feature destinations that are not implemented yet.
- Kept the current authenticated user scoped to the normal global menu; elevated Club and Super Admin menus are documented but not exposed without server-backed roles.
- Extracted reusable home content so it can be rendered inside the application shell.
- Expanded the widget test to verify menu labels after mock authentication.

## Verification

- `flutter analyze` — passed.
- `flutter test` — all tests passed.
- `flutter build web` — passed.

## Notes

- The repository already contained unrelated uncommitted environment and Supabase files; they were preserved and not included in this navigation change.
- Club switching and role-specific menu visibility will be connected after server-authorized membership data is available.
