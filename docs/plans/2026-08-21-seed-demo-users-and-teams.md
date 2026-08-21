# Seed demo users and teams

- Date: 2026-08-21
- Request: Create fake Auth users for demo players and add three to four demo teams.
- Scope: Development seed data only; no schema or production authorization changes.

## Assumptions

- The demo Club remains the existing Sydney Nepali Community Cricket Club.
- Four synthetic teams are desired, with the existing eleven synthetic players distributed across them.
- Seed-created Auth identities are local-only test identities with no usable password or real contact details.

## Affected files

- `supabase/seed.sql`
- `supabase/README.md`

## Implementation steps

1. Insert deterministic synthetic Auth identities before dependent Club/player records.
2. Keep the existing deterministic Club and admin owner resolution.
3. Create four teams and assign players to teams with stable IDs and cricket roles.
4. Add player memberships and profile links so each seeded player is also an Auth-backed user.
5. Validate SQL ordering, idempotency, and foreign-key references.

## Verification

- Static SQL structure and identifier checks.
- Run local Supabase database checks if a local Supabase configuration is available.

## Risks and limitations

- Direct `auth.users` seed rows are intended only for local development and may depend on the local Supabase Auth schema version.
- These identities have no real credentials and must not be used as production accounts.
