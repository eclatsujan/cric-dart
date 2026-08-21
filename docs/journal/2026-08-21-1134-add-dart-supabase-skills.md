# Add Dart and Supabase skills

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-add-dart-supabase-skills.md)

## Description

Added repository-local agent skills for the Flutter/Dart codebase and future Supabase integration work.

## Content

- Added `.agents/skills/dart/SKILL.md` with project conventions for Flutter structure, Provider state, async behavior, configuration, testing, and platform boundaries.
- Added `.agents/skills/supabase/SKILL.md` with guidance for environment-driven setup, adapter boundaries, Supabase Auth phone OTP, session lifecycle, RLS, migrations, and safe verification.
- Updated the plan to record completion and the unavailable PyYAML-based validator.

## Verification

- `git diff --check` passed.
- Ruby YAML parsing checked both skill frontmatter and required `name`/`description` fields.
- Checked both skill files and the plan/journal for trailing whitespace.
- Reviewed the final skill content and repository status.
- Not run: `quick_validate.py` because the environment lacks the Python `yaml` module (`ModuleNotFoundError: No module named 'yaml'`).

## Notes

- No application dependencies, Supabase project configuration, credentials, or remote resources were changed.
