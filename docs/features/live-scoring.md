# Live scoring

- Priority: P0
- Status: Initial admin-only scoring slice implemented; full live scoring remains planned
- Owner: Club Editor and authorized scorer

## Goal

Record a cricket match ball by ball and publish a reliable live scoreboard.

## Requirements

- Record innings, over, delivery, striker, non-striker, bowler, runs, extras, legal-ball state, boundary, wicket, dismissal, and fielders.
- Support batter, bowler, innings, partnership, fall-of-wicket, and team summaries.
- Keep ordered score events as the source for derived totals.
- Enforce scorer permissions and match revision/idempotency checks.
- Support corrections without deleting the original event history.
- Initially allow only Club Admins to record a simple legal-ball run or wicket event.
- Enforce the selected ruleset's over and wicket limits; for the seeded T20 ruleset, an innings ends at 20 overs or 10 wickets.
- Show the selected striker, non-striker, and bowler for every recorded delivery.

## Acceptance criteria

- Legal balls and overs are calculated correctly for the selected ruleset.
- Extras and wickets are credited to the correct scorecard categories.
- Concurrent or repeated submissions do not double-count a delivery.
- An authorized correction is auditable and updates derived summaries.

## Dependencies

[Fixtures and match setup](fixtures-and-match-setup.md), [Offline scoring and sync](offline-scoring-and-sync.md), cricket knowledge base.
