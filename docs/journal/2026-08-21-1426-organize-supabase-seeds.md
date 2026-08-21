# Organize Supabase seeds

- Date: 2026-08-21
- Plan: [organize-supabase-seeds.md](../plans/2026-08-21-organize-supabase-seeds.md)

## Description

Split the monolithic Supabase development seed into ordered child files and updated the repository seeding skill to document the new structure.

## Content

- Changed `supabase/seed.sql` into a CLI include manifest.
- Added focused seeds for rulesets, demo Auth users, Club/memberships, and teams/players under `supabase/seeds/`.
- Updated `supabase/README.md` with the seed order and local-only Auth guidance.
- Updated `.agents/skills/supabase-migrations-and-seeding/SKILL.md` with child seed conventions, dependency ordering, and local fake-user rules.

## Verification

- `git diff --check` — passed.
- Manual frontmatter and seed manifest checks — passed.
- Child seed file and dependency-order checks — passed.
- `skill-creator/scripts/quick_validate.py` — not run successfully because Python module `yaml` is unavailable.
- Supabase database lint — not run: local Postgres was not available at `127.0.0.1:54322`.

## Notes

- `supabase/seed.sql` remains the only CLI entrypoint; child files are not intended to be run independently without their prerequisites.
