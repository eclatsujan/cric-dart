# Navigation and menus

- Owner: Product and Flutter application shell
- Status: Initial shell implemented; role-backed destinations are staged

## Goal

Provide consistent navigation for public users, authenticated users, Club members, Club editors, Club admins, and Super Admins while keeping Club data isolated by server-authorized context.

## Global menus

- Home
- Live Matches
- Fixtures
- Results
- Clubs
- Players
- Notifications
- Search
- Profile
- Settings
- Help & Support
- Sign Out

## Role menus

### Audience

- Home
- Live Scores
- Upcoming Matches
- Results
- Scorecards
- Clubs
- Teams
- Players
- Search
- About
- Sign In

### Normal user

- Home
- Discover Clubs
- My Clubs
- Create a Club
- Join Club / Invitations
- Players
- Live Scores
- Fixtures
- Results
- Notifications
- Profile
- Settings

### Club Admin

- Club Dashboard
- Club Switcher
- Club Profile
- Teams
- Players
- Squads
- Members
- Invitations
- Roles & Permissions
- Seasons
- Competitions
- Fixtures
- Matches
- Match Captains
- Live Scoring
- Scorecards
- Results
- Statistics
- Announcements
- Club Settings
- Audit Log

### Club Editor

- Club Dashboard
- Teams
- Players
- Squads
- Seasons
- Competitions
- Fixtures
- Matches
- Match Captains
- Live Scoring
- Scorecards
- Results
- Statistics
- Announcements

### Club Member or Player

- Club Home
- Club Profile
- My Teams
- My Matches
- Match Availability
- Fixtures
- Results
- Scorecards
- Statistics
- Announcements
- My Profile

### Super Admin

- Platform Dashboard
- Users
- Clubs
- Club Approvals
- Club Status
- Roles & Permissions
- Matches
- Scorecards
- Sports
- Cricket Rulesets
- Runtime Configuration
- Provider Configuration
- Feature Flags
- Moderation
- Support
- Reports
- Audit Logs
- System Health
- Platform Settings

## Responsive behavior

- Wide layouts use a navigation rail with a selected destination.
- Narrow layouts expose Home, Matches, Clubs, Notifications, and More as primary destinations.
- More contains Profile, Settings, Help, and Sign Out.
- A Club switcher is shown only after server-authorized memberships are available.

## Authorization

- Menu visibility is a presentation concern; Supabase RLS or trusted server functions remain authoritative.
- Club Admin menus are scoped to the selected Club.
- Super Admin menus are never granted based on local configuration or a client-provided role.
- Unimplemented destinations display a clear unavailable state until their feature is delivered.

## Acceptance criteria

- Authenticated users can navigate to the current global destinations.
- The same shell works in Chrome development mode and on narrow mobile layouts.
- Elevated Club and Super Admin menus are not shown to the current normal user.
- Logout remains available from the More menu and clears the authenticated state.

## Dependencies

[Core feature list](../core/feature-list.md), [Club membership and roles](club-membership-and-roles.md), [Super Admin platform management](super-admin-platform-management.md), [Web-based local testing](web-based-local-testing.md).
