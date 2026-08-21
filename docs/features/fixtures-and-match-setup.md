# Fixtures and match setup

- Priority: P0
- Status: Planned
- Owner: Club Admin and Editor

## Goal

Create a ruleset-aware match before live scoring begins.

## Requirements

- Store teams, venue, schedule, timezone, format, competition, ruleset/version, and status.
- Support toss, toss winner, toss decision, innings order, officials, scorers, and nominated squads.
- Separate draft, scheduled, live, completed, abandoned, and cancelled states.
- Prevent scoring until required setup is complete or an authorized override is recorded.

## Acceptance criteria

- The match retains its ruleset and setup history.
- A match can be edited before start according to permissions.
- Once live or finalized, changes require an auditable correction path.

## Dependencies

[Teams, players, and squads](teams-players-and-squads.md), [Match captaincy](match-captaincy.md), cricket ruleset.
