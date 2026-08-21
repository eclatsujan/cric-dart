# Match-specific captaincy

- Priority: P0
- Status: Planned
- Owner: Club Admin and Editor

## Goal

Allow captaincy to change from match to match without changing a player’s identity or Club membership.

## Requirements

- Store one active nominated captain per team per match.
- Select the captain from that match’s nominated squad.
- Keep any Club-level preferred captain as optional metadata only.
- Support a nominated deputy/acting captain when the captain becomes unavailable.
- Record before-match changes and in-match acting-captain changes with actor, reason, time, and effective delivery where applicable.
- Preserve historical captaincy; never update old matches when a Club preference changes.

## Acceptance criteria

- Player A can captain Match 1 and Player B can captain Match 2.
- Only one active captain exists for a team in a match.
- Historical scorecards show the captain active for that match.
- Captain changes are visible to authorized administrators and included in audit history.

## Dependencies

[Teams, players, and squads](teams-players-and-squads.md), [Fixtures and match setup](fixtures-and-match-setup.md), cricket knowledge base.
