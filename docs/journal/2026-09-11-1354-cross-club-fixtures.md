# Support cross-Club fixtures

- Date: 2026-09-11
- Plan: [cross-Club fixtures](../plans/2026-09-11-cross-club-fixtures.md)

## Description

Allow a team manager to create a fixture against a team from another active Club without managing both Clubs.

## Content

- Updated the match repository contract and implementations to list teams and matches across Clubs.
- Updated the fixture dialog to show each team’s Club and use the home team’s Club as the fixture owner.
- Added a forward Supabase migration allowing active cross-Club opponents while preserving manager/Admin insert authorization.
- Updated the team-managed-fixtures feature documentation and mock validation message.

## Verification

- `git diff --check` — passed.
- Static migration review — passed.
- Dart formatting, analyzer, and tests — not run because Dart/Flutter are unavailable on the host.

## Notes

- Existing matches retain their owning Club.
- Explicit fixture invitation/acceptance is deferred; either participating team manager may create the fixture.
