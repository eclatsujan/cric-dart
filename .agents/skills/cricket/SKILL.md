---
name: cricket
description: Model cricket rules and scoreboard workflows for this application, including matches, innings, deliveries, scoring, dismissals, squads, and match-specific captaincy.
metadata:
  short-description: Apply cricket knowledge to the scoreboard domain
---

# Cricket domain

Use this skill when designing, implementing, or reviewing cricket features in the scoreboard application. Read [the cricket knowledge base](references/cricket-knowledge-base.md) before making domain or schema decisions.

## Core rules for this product

- Keep club roster membership separate from a match’s nominated squad or playing XI.
- Keep a player’s general club role separate from their cricket role in a match. A player may be a batter, bowler, wicketkeeper, all-rounder, captain, or vice-captain depending on the relevant team and match.
- Store captaincy on the match-team or match-participant record, not only on the player or club record. The same player can captain one match and not captain another; a different player can captain the next match.
- Support an acting captain/deputy for a match when the nominated captain becomes unavailable. Preserve the original nomination and record the change with an audit event.
- Make score state event-driven and traceable to innings, over, delivery, and scoring events. Do not derive a match score from a single mutable total without retaining the underlying events.
- Treat format and competition playing conditions as configuration. Do not hard-code T20, ODI, Test, junior, or local-league assumptions into the core model.
- Distinguish MCC Laws from ICC or local competition playing conditions. When they conflict or add detail, the selected competition ruleset controls the match.

## Before changing code

Identify the match format, ruleset, teams, scheduled date, venue, nominated players, toss result, innings order, and who is authorized to score or correct the match. For a new feature, define the user-visible state and the validation invariants before adding fields or screens.

## Minimum quality bar

- Validate that a match captain belongs to the relevant nominated squad and that only one active captain exists per team per match.
- Preserve score corrections and captain changes as auditable events; do not silently overwrite history.
- Cover ordinary scoring, extras, wickets, innings completion, revised targets, abandoned/no-result matches, and invalid input in tests.
- Use the project’s Dart/Flutter and Supabase skills for implementation, configuration, persistence, RLS, and verification details.

This skill is a product-domain guide, not a substitute for the competition’s official playing conditions or an umpire’s decision.
