# Live match view

- Priority: P0
- Status: Planned
- Owner: Audience

## Request

Turn the Live Matches destination into a useful live scoreboard view.

## Scope

- Display current score, wickets, innings, and overs for every live match.
- Refresh the list and scores automatically while the screen is open.
- Keep viewer access read-only and reuse the existing repository interface.

## Non-goals

- Push/realtime subscriptions, commentary, notifications, or full player
  scorecards.
- Changes to scoring permissions or database schema.

## Acceptance criteria

- A live match card shows its latest available score.
- The screen refreshes without requiring navigation away and back.
- Matches that become completed leave the live list after refresh.
- Errors, empty state, and manual refresh remain available.

## Implementation

1. Add score loading and periodic refresh to the live/history list screen.
2. Render score summaries on match cards and preserve read-only detail view.
3. Verify formatting, analyzer, tests, and diff checks.
4. Record actual changes in the repository journal.

## Risks and follow-ups

- Five-second polling is intentionally simple; Supabase Realtime can replace
  it later without changing the UI’s repository boundary.
