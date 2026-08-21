# Cricket knowledge base

This reference describes the stable domain concepts needed for a first cricket scoreboard. Rules that vary by competition must be supplied by a selected ruleset and verified against the current competition regulations.

## Authority and rule versions

- [MCC Laws of Cricket](https://www.lords.org/mcc/the-laws) are the primary source for the Laws of cricket. MCC is the custodian of the Laws, while ICC and other governing bodies can add playing conditions.
- [MCC Law 1: The players](https://www.lords.org/mcc/the-laws/the-players) covers nominated players, replacements, captains, and deputy captains.
- [ICC playing conditions](https://www.icc-cricket.com/about/cricket/rules-and-regulations/playing-conditions) provide format and competition-specific conditions for Test, ODI, T20I, and other events.
- [ICC scoring explanation](https://www.icc-cricket.com/news/how-to-score) is useful for communicating basic run scoring, boundaries, and extras.

Never copy a competition-specific limit into the universal model. Store the applicable ruleset/version with the match.

## What happens in a cricket match

1. Two teams are selected for a match. The competition ruleset determines squad size, playing-XI limits, replacements, and eligibility.
2. Each team nominates its players before the toss. A captain represents each team for the toss and match responsibilities.
3. The toss determines which team chooses to bat or field first.
4. An innings is played by one team batting and the other fielding. The batting side scores runs; the fielding side attempts to dismiss batters and restrict runs.
5. An innings is divided into overs. An over contains valid deliveries under the applicable ruleset; illegal deliveries such as wides and no-balls generally require the over to continue.
6. Each delivery can produce batter runs, extras, a wicket, or no score. The score is updated at delivery level and aggregated into batting, bowling, innings, and match summaries.
7. An innings ends when its allotted overs are used, the required number of wickets fall, the target is reached, the captain declares/forfeits where allowed, or a ruleset-specific interruption or result applies.
8. The match result is calculated from completed innings and the ruleset. Outcomes include a win by runs, a win by wickets, tie, draw, no result, abandoned, conceded, or awarded match as applicable.

## Scoring concepts

Track the team total and its components separately:

- Batter runs: runs credited to the striker from the bat.
- Extras: wides, no-balls, byes, leg byes, and penalty runs. The exact treatment and limits come from the ruleset.
- Total runs: batter runs plus extras credited to the innings.
- Balls: distinguish legal balls from deliveries, because wides and no-balls affect over completion differently.
- Overs: present as completed overs and remaining legal balls; do not treat `1.5 overs` as a decimal quantity. Store balls or `(overs, legal_balls)` structurally.
- Wickets: record the dismissed batter, dismissal kind, bowler credit where applicable, fielder(s) where applicable, delivery, and time/order.
- Partnerships and fall of wickets: derive from the ordered delivery/event stream, but allow corrections with an audit trail.

## Common delivery outcomes

A delivery may record zero or more batter runs, extras, a boundary, a wicket, and fielding details. Common dismissal kinds include bowled, caught, caught and bowled, leg before wicket, run out, stumped, hit wicket, hit the ball twice, obstructing the field, and timed out. Availability and exact behavior can vary with the ruleset, so represent the dismissal kind as an extensible value rather than a fixed UI-only list.

For bowling summaries, track legal balls, maidens where applicable, runs conceded, wickets credited to the bowler, wides, no-balls, and over-by-over figures. Do not credit every dismissal to the bowler; the Laws determine which dismissals count as bowler wickets.

## Match-specific captaincy

Captaincy is a match assignment, not a permanent player attribute:

- A club may have a preferred or registered captain, but this must not determine every match automatically.
- For each match and team, select one nominated player as `match_captain_id`.
- A player can be captain for Match A and a non-captain player for Match B.
- A captain change before the match should replace the match assignment while preserving who changed it, when, and why.
- If the captain becomes unavailable during the match, select a valid nominated deputy/acting captain and record the effective time or delivery. Do not rewrite the original toss or nomination history.
- A substitute fielder is not automatically a captain. Apply the current Laws and competition conditions when determining whether a player can act as captain.
- Use an audit/event record for captain changes so scorecards and administrators can explain which captain was active at each point.

Useful conceptual fields are:

```text
match_team
  match_id
  team_id
  nominated_player_ids
  match_captain_id
  acting_captain_id (nullable)
  captain_change_reason (nullable)
  captain_changed_at (nullable)

captaincy_event
  match_team_id
  from_player_id (nullable)
  to_player_id
  event_type: nominated | changed_before_play | acting_during_match | restored
  effective_delivery_id (nullable)
  recorded_by
  recorded_at
```

The exact schema is an implementation decision; the invariant is that captaincy belongs to a team’s participation in one match and is historically traceable.

## Required product concepts

The first scoreboard will typically need these concepts, even if they are implemented across different tables or models:

- Club and team identity.
- Player profile and club/team membership.
- Match, venue, schedule, status, format, and ruleset version.
- Match teams, toss, nominated squad, playing XI, captain, deputy, wicketkeeper, and replacements.
- Innings, batting side, fielding side, target, overs/balls, declarations, interruptions, and result.
- Delivery events, batter, non-striker, bowler, runs, extras, legal-ball status, wicket, dismissal, and fielders.
- Officials, scorers, approvals, corrections, and audit history.
- Public scorecard/read model separate from privileged editing and administration operations.

## Format-aware behavior

At minimum, make these configurable: maximum overs, innings count, wickets, interval rules, follow-on/declaration support, tie/no-result rules, super overs, powerplays, bowling limits, replacement/substitute rules, and rain-interruption target calculations. A local club match may use simplified or custom conditions; label those conditions and retain the source/version used.

## Implementation guidance

- Prefer immutable match events plus derived summaries so corrections can be explained and replayed.
- Use integers for runs, wickets, and legal balls. Represent rates as calculated values, not authoritative stored totals.
- Keep player identity stable even when a player changes clubs or roles; memberships and match participation are time-scoped.
- Enforce club isolation in persistence and authorization. Public scorecards may be readable without granting edit access.
- Treat a score as provisional until authorized scorers or officials publish/finalize it; after finalization, corrections should be explicit and auditable.
