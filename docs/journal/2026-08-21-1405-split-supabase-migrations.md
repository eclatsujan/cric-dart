# Split Supabase migrations by feature

- Date: 2026-08-21
- Plan: [split Supabase migrations plan](../plans/2026-08-21-split-supabase-migrations.md)

## Description

Reorganized the initial Supabase schema so each cohesive feature has its own ordered migration, and documented the convention for future SQL work.

## Content

- Replaced the monolithic scoreboard migration with six ordered migrations covering core/auth, clubs and memberships, teams and players, matches and captaincy, scoring and audit, and access policies.
- Preserved the existing tables, indexes, helper functions, triggers, captain validation, and RLS policies.
- Added migration-history guidance for environments that may already have applied the old migration.

## Verification

- Confirmed the six migration filenames sort in dependency order.
- Confirmed each migration contains SQL statements and all dollar-quoted blocks are balanced.
- Supabase CLI lint not run: the repository has no `supabase/config.toml`, and the CLI could not write its telemetry file in the sandbox.

## Notes

- Existing populated environments require an explicit migration-history or baseline strategy before applying the replacement files.
