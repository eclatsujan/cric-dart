# Create migration and seeding separation skill

- Date: 2026-08-21
- Status: Complete

## Request

Create a repository skill that ensures database migrations and seed data are separated correctly as new Supabase changes are introduced.

## Scope

- Add an automatically discoverable `.agents/skills/supabase-migrations-and-seeding/SKILL.md`.
- Define decision rules for schema changes, RLS/functions, fixtures, demo data, and auth-dependent data.
- Define naming, ordering, idempotency, review, and verification rules.
- Make local versus remote execution boundaries explicit.
- Preserve the existing Supabase README and migration structure.

## Affected files

- `.agents/skills/supabase-migrations-and-seeding/SKILL.md`
- `.agents/skills/supabase-migrations-and-seeding/agents/openai.yaml`
- `docs/journal/2026-08-21-<time>-create-migration-seeding-skill.md`

## Implementation steps

1. Initialize the skill directory using the skill-creator workflow. Done.
2. Replace the scaffold with concise repository-specific guidance. Done.
3. Validate the skill structure and inspect the final diff. Structure inspected; official validator was blocked by missing PyYAML.
4. Record the change in the repository journal. Done.

## Acceptance criteria

- The skill clearly answers whether a new change belongs in a migration, seed, both, or neither.
- It prevents fake auth users and secrets in seed data.
- It requires idempotent, deterministic development seed data.
- It separates schema deployment from data loading and warns against remote reset/destructive actions.
- The skill passes the official quick validator.

## Risks and open decisions

- The skill should guide decisions without replacing feature-specific Supabase, Postgres, or product-domain guidance.
- The exact remote deployment command remains environment-specific and must not be inferred from the skill.
