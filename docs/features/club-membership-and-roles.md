# Club membership and roles

- Priority: P0
- Status: Planned
- Owner: Club Admin

## Goal

Provide scoped access for users who belong to one or more Clubs.

## Roles

- Club Admin: manages one Club and its users, teams, settings, and content.
- Editor: manages fixtures, squads, scoring, and scorecards within one Club.
- Member: participates in Club activity with assigned permissions.
- Player: a Club/team association; cricket roles may vary by match.

## Requirements

- Store membership and role per Club, not globally on the user.
- Support invitations, acceptance, suspension/removal, and role changes.
- Enforce permissions server-side with `club_id` isolation and RLS/policies.
- Audit role and membership changes.

## Acceptance criteria

- One user can have different roles in different Clubs.
- A Club Admin cannot read or change another Club’s private data.
- UI visibility never acts as the only authorization control.

## Dependencies

[Club registration](club-registration.md), [Super Admin platform management](super-admin-platform-management.md).
