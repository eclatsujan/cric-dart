# Teams, players, and squads

- Priority: P0
- Status: Planned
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

## Dependencies

[Club membership and roles](club-membership-and-roles.md), [Fixtures and match setup](fixtures-and-match-setup.md), cricket ruleset.
