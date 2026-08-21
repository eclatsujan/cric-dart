# Teams, players, and squads

- Priority: P0
- Status: Player roster implemented; teams and squads planned
- Owner: Club Admin and Editor

## Goal

Represent Club teams and eligible players while keeping roster membership separate from match selection.

## Requirements

- Manage teams, seasons, competitions, and player profiles.
- Track Club/team membership and status independently from a match squad.
- Support cricket roles such as batter, bowler, all-rounder, and wicketkeeper.
- Select a nominated squad/playing XI for each match.
- Validate player eligibility against the selected competition ruleset.

## Acceptance criteria

- A player can belong to a Club roster without being selected for every match.
- A match stores the selected players at that time, preserving historical scorecards.
- Role changes do not rewrite old match participation.

## Current implementation

- Club detail screens show Club-scoped Players.
- Players can be added with Batter, Bowler, All-rounder, or Wicketkeeper roles in mock mode.
- The repository boundary supports reading Supabase players through team membership.
- Team assignment, seasons, competitions, and match squads remain follow-up features.

Mock mode includes an 11-player synthetic Sydney Nepali community XI to exercise roster and role screens. The names are fictional development data, not an official competition roster.

## Dependencies

[Club membership and roles](club-membership-and-roles.md), [Fixtures and match setup](fixtures-and-match-setup.md), cricket ruleset.
