# Create migration and seeding separation skill

- Date: 2026-08-21
- Plan: [Create migration and seeding skill](../plans/2026-08-21-create-migration-seeding-skill.md)

## Description

Added repository guidance for deciding whether Supabase changes belong in migrations, seed data, both, or neither.

## Content

- Added the automatically discoverable `supabase-migrations-and-seeding` skill.
- Defined migration responsibilities for schema, constraints, functions, RLS, policies, and forward backfills.
- Defined seed responsibilities for deterministic development/reference data and auth-dependent prerequisites.
- Added rules preventing fake Auth identities, secrets, real personal data, destructive resets, and hidden schema changes in seed SQL.
- Added workflow, file naming conventions, review checklist, and local/remote execution boundaries.
- Added generated UI metadata in `agents/openai.yaml`.

## Verification

- Skill structure and frontmatter inspected.
- `git diff --check` — passed.
- Official `quick_validate.py` — not completed because the environment lacks the Python `yaml` module.

## Notes

- No database migration, seed, or remote Supabase operation was performed.
