---
name: supabase-migrations-and-seeding
description: Decide whether Supabase changes belong in migrations, seed data, or both, and keep schema deployment separate from deterministic development data.
---

# Supabase migrations and seeding

Use this skill whenever adding or changing Supabase SQL, database schema, RLS policies, database functions, fixtures, demo records, or reset data in this repository.

## Decision boundary

Put a change in a migration when it changes the database contract or behavior:

- tables, columns, constraints, indexes, extensions, triggers, or functions;
- RLS enablement, policies, grants, views, or RPC interfaces;
- data transformations required to move existing production records safely;
- forward-compatible backfills that must run once as part of deployment.

Put a change in `supabase/seeds/` when it supplies repeatable development or test records:

- rulesets, demo Clubs, teams, Players, fixtures, and score examples;
- local fixtures that are safe to recreate or upsert;
- reference data that is required for local development but is not a user-created record.

Use both when a feature needs a schema change plus sample records. The migration creates the contract first; the ordered seed files insert data only after that contract exists. Do not hide schema creation inside seed SQL.

Do not add a database change when the request is only Flutter UI state, client configuration, or a remote operational setting. Keep provider credentials, service-role keys, OTPs, and real personal data out of both migrations and seed files.

## Migration rules

- Create one ordered timestamped migration for each cohesive schema change.
- Keep shared dependencies before dependent tables, functions, and policies.
- Never edit an already-applied migration to change remote behavior; add a forward migration.
- Keep migrations focused: do not mix unrelated tables, policies, feature flags, or demo records.
- Add constraints and indexes with the table they protect or support.
- Enable RLS and add positive/negative policies for every client-accessible table.
- Make backfills explicit, bounded, and safe to rerun or make them fail clearly before changing data.
- Preserve historical cricket facts: do not rewrite match-specific squads or captaincy when changing Club or Player metadata.

## Seed rules

- Make seed data deterministic and idempotent with stable identifiers and appropriate `ON CONFLICT` handling.
- Respect foreign-key order: reference data, parent records, memberships, teams, Players, team membership, then matches and scoring events.
- Never put passwords, phone numbers, access tokens, or service-role keys in seed files.
- Keep local-only fake Auth identities in a separate, explicitly named seed file such as `01_demo_auth_users.sql`; use stable `.test` identities with no usable credentials and never apply them to production.
- When a non-demo row requires an Auth identity, resolve an existing test user and skip with a clear notice if none exists; do not silently attach data to an arbitrary production user.
- Mark synthetic records as demo/test data and do not present them as an official roster or competition result.
- Keep seed data separate from production content and avoid destructive deletes or resets.
- If a seed needs a transaction or server-side function for atomicity, document that dependency rather than partially inserting records.

## Workflow

1. Inspect the current migrations, `supabase/seed.sql` manifest, child files in `supabase/seeds/`, schema dependencies, and migration history.
2. Classify every requested change as migration, seed, both, or neither before editing.
3. Create the plan before mutating repository files.
4. Add the smallest forward migration and/or deterministic seed change in a focused child file.
5. Review SQL for ordering, constraints, RLS, auth dependencies, rerun behavior, and secret leakage.
6. Verify locally with the available Supabase/Postgres checks. If local services are unavailable, report that explicitly and perform static checks instead.
7. Apply migrations and seed only to an explicitly authorized target. Never reset a remote project as a shortcut.
8. Record the actual change and verification in the repository journal.

## File conventions

- Migrations: `supabase/migrations/YYYYMMDDHHMMSS_<cohesive-feature>.sql`.
- Development data: `supabase/seeds/<order>_<purpose>.sql`, included by the root `supabase/seed.sql` manifest.
- Keep child seed files ordered by foreign-key dependencies and make each file independently understandable.
- Keep `supabase/README.md` aligned with migration ordering, seed file order, prerequisites, and local/remote execution instructions.

## Completion checklist

- [ ] The migration/seed/both decision is recorded in the plan.
- [ ] No schema definition is hidden in seed SQL.
- [ ] Migration ordering and dependency references are valid.
- [ ] Seed identifiers and upserts are deterministic.
- [ ] Auth-dependent data has an explicit existing-user prerequisite.
- [ ] RLS and authorization remain server-enforced.
- [ ] No secrets or real personal data were added.
- [ ] Static or database verification was run and limitations recorded.
- [ ] A repository journal entry records the actual change.
