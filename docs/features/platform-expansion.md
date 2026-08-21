# Platform expansion

- Priority: P2
- Status: Planned
- Owner: Platform

## Goal

Extend the platform to competitions, tournaments, public discovery, notifications, and additional sports without destabilizing the cricket core.

## Requirements

- Support multiple competitions and custom local rulesets.
- Add tournament brackets, points tables, net run rate, and tie-breakers.
- Add public profiles, privacy controls, push notifications, and deep links.
- Keep identity, Club, membership, authorization, and platform administration reusable.
- Add new sports through sport-specific rules/scoring adapters rather than branching core identity or Club logic.

## Acceptance criteria

- A competition can select a versioned ruleset without changing the universal match model.
- Existing cricket scorecards remain readable after expansion.
- A new sport does not bypass Club isolation or platform authorization.

## Dependencies

[Scorecards and match results](scorecards-and-results.md), [Runtime configuration and provider fallback](runtime-config-and-provider-fallback.md), sport adapter architecture.
