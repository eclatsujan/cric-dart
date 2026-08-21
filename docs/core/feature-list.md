# Cricket scoreboard — core feature list

This is the product feature roadmap for the first cricket release. Cricket rules, scoring, innings, and match-specific captaincy are defined in the [cricket knowledge base](../../.agents/skills/cricket/references/cricket-knowledge-base.md).

## Product boundaries

- **Audience**: public users who browse clubs, fixtures, live scores, scorecards, and results.
- **Normal user**: a verified mobile user who can create a Club or accept an invitation to one.
- **Club**: an independent organization with teams, players, members, matches, and club settings.
- **Club Admin**: manages one Club, its people, teams, permissions, and content.
- **Club Editor**: manages fixtures, squads, scoring, and scorecard content within one Club.
- **Member**: an invited Club participant with the permissions granted by the Club.
- **Player**: a person associated with a Club/team; cricket roles are match-specific where appropriate.
- **Super Admin**: manages the entire platform, including Clubs, users, configuration, moderation, and support operations.

Club is not a user role. A user may belong to multiple Clubs with different roles. A player’s captaincy is assigned per match, so the same player may captain one match and not another.

## Release roadmap

### P0 — foundation and identity

- [Mobile SMS authentication](../features/mobile-sms-authentication.md), including session lifecycle and safe error states.
- Normal verified user profile.
- [Club registration](../features/club-registration.md), owned by the verified user who submits it.
- [Club membership and roles](../features/club-membership-and-roles.md), including invitations and role management.
- [Super Admin platform management](../features/super-admin-platform-management.md).

### P0 — club and cricket setup

- [Teams, players, and squads](../features/teams-players-and-squads.md), including seasons and competition eligibility.
- [Fixtures and match setup](../features/fixtures-and-match-setup.md).
- [Match-specific captaincy](../features/match-captaincy.md).

### P0 — scoring and public scoreboard

- [Live scoring](../features/live-scoring.md), including toss, innings, deliveries, extras, wickets, and corrections.
- [Scorecards and match results](../features/scorecards-and-results.md), including public read-only scorecards.

### P1 — operations and resilience

- [Web-based local development and testing](../features/web-based-local-testing.md).
- [Offline scoring and synchronization](../features/offline-scoring-and-sync.md).
- [Runtime configuration and provider fallback](../features/runtime-config-and-provider-fallback.md).

### P1 — club growth

- [Club growth and statistics](../features/club-growth-and-statistics.md).

### P2 — platform expansion

- [Platform expansion](../features/platform-expansion.md).

## Permission summary

| Capability | Audience | Member/Player | Editor | Club Admin | Super Admin |
|---|---:|---:|---:|---:|---:|
| Browse public scores | Yes | Yes | Yes | Yes | Yes |
| View private Club data | No | Assigned Club | Assigned Club | Assigned Club | Yes |
| Edit own profile | Limited | Yes | Yes | Yes | Yes |
| Manage squads and fixtures | No | No | Yes | Yes | Yes |
| Score and correct matches | No | By assignment | Yes | Yes | Yes |
| Manage Club members/roles | No | No | No | Yes | Yes |
| Create Club | No | Yes, after verification | Yes | Yes | Yes |
| Manage all Clubs/platform config | No | No | No | No | Yes |

Permissions must be enforced by the server/database authorization layer, not only by hiding Flutter UI controls.

## Core acceptance criteria

- A new Club can only be created by a verified normal user, and that user becomes the initial Club Admin/owner.
- One user can belong to multiple Clubs and have different roles in each Club.
- A match stores its own nominated squad and captain; changing the Club’s preferred captain does not rewrite historical matches.
- An authorized scorer can record a score while offline, see pending sync state, and safely retry after reconnection.
- SMS verification cannot be completed offline, but an existing valid session can open permitted cached data offline.
- Supabase provider failure can be handled by a server-controlled fallback without a mobile release or provider credential in the app.
- Super Admin can manage the whole platform; Club Admin cannot access another Club’s private data.
