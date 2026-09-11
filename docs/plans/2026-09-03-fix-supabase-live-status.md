# Fix Supabase live match visibility

- Date: 2026-09-03
- Request: Make fixtures appear in Live Matches after scoring starts.
- Scope: Supabase match lifecycle update and regression documentation.
- Assumption: The first persisted delivery is the authoritative transition to
  live, while completed matches retain completed status.

## Implementation

1. Update the parent match to `live` after a non-final delivery is persisted.
2. Preserve the existing `completed` transition for a finished match.
3. Verify analyzer, tests, and diff checks.

## Risks

- Delivery and match-status writes are separate PostgREST operations; a later
  transaction/RPC can make this transition atomic.
