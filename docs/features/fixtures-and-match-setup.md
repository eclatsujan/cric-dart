# Fixtures and match setup

- Priority: P0
- Status: Initial fixture creation implemented; full match setup remains planned
- Owner: Club Admin and Editor

## Goal

Create a ruleset-aware match before live scoring begins.

## Requirements

- Store teams, venue, schedule, timezone, format, competition, ruleset/version, and status.
- Support toss, toss winner, toss decision, innings order, officials, scorers, and nominated squads.
- Separate draft, scheduled, live, completed, abandoned, and cancelled states.
- Prevent scoring until required setup is complete or an authorized override is recorded.
- In the first slice, Club Admins can create a scheduled fixture between two distinct teams from the same Club.

## Acceptance criteria

- The match retains its ruleset and setup history.
- A match can be edited before start according to permissions.
- Once live or finalized, changes require an auditable correction path.

## Dependencies

[Teams, players, and squads](teams-players-and-squads.md), [Match captaincy](match-captaincy.md), cricket ruleset.
