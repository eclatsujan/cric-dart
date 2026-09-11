# Team-managed fixtures

- Priority: P0
- Status: Complete
- Owner: Team managers and Club Admins

## Goal

Allow one user to manage multiple teams and create fixtures between two teams
without requiring Club Admin status for every fixture.

## Requirements

- A team can have multiple active managers.
- A user can manage multiple teams.
- A fixture is between two distinct teams from the same Club.
- A manager of either participating team can create and score the fixture.
- Club Admins retain access as a backward-compatible fallback.
- Supabase RLS remains the authorization boundary.

## Non-goals

- Cross-Club fixtures, team invitations UI, or replacing Club membership.
- Changing match-specific squads, captaincy, or scoring event history.

## Acceptance criteria

- Team manager records are persisted and protected by RLS.
- Fixture creation is permitted for a manager of either team.
- Existing Club Admin fixture and scoring access continues to work.
- The Flutter fixture screen no longer blocks non-admin team managers.

## Assigning managers

Club Admins assign a user to a team through `team_managers`. The assignment is
separate from Club membership and can be repeated for multiple teams:

```sql
insert into public.team_managers (team_id, user_id, role, status)
values ('TEAM_UUID', 'USER_UUID', 'manager', 'active');
```

## Implementation

1. Add a forward migration for team managers and team-aware fixture/scoring
   policies.
2. Remove the Club Admin-only UI gate and improve the no-team guidance.
3. Keep mock mode permissive for deterministic local fixture tests.
4. Verify SQL statically, run analyzer/tests, and journal the change.

## Open decisions

- Add a team-manager invitation/assignment screen in a follow-up.
- Decide whether competition organizers may authorize cross-Club fixtures.
