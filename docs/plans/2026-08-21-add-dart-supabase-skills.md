# Add Dart and Supabase skills

- Date: 2026-08-21
- Status: Complete

## Request

Inspect this Flutter repository and create reusable repository-local skills for Dart/Flutter and Supabase development.

## Scope

- Add a `dart` skill under `.agents/skills/` for the project’s Flutter/Dart conventions.
- Add a `supabase` skill under `.agents/skills/` for safe Supabase integration, especially authentication and database access.
- Keep the skills concise, discoverable, and aligned with the existing repository skill format.
- Do not add the Supabase dependency or change application code as part of this request.

## Assumptions

- The skills are intended for future agent work in this repository.
- The current app is Flutter-based, uses Provider and SharedPreferences, and currently simulates OTP authentication.
- Supabase guidance should be applicable when integration is introduced, without claiming that Supabase is already configured.

## Affected files

- `.agents/skills/dart/SKILL.md`
- `.agents/skills/supabase/SKILL.md`
- `docs/journal/2026-08-21-<time>-add-dart-supabase-skills.md`

## Implementation steps

1. Write the Dart skill with project-specific coding, architecture, async, state, and test guidance. Done.
2. Write the Supabase skill with environment, adapter, auth, RLS, query, and migration guidance. Done.
3. Validate both skill documents and inspect the final diff. Done; the bundled validator was unavailable because its PyYAML dependency is not installed, so the frontmatter and diff were checked manually.
4. Record the actual changes and verification in the repository journal. Done.

## Verification

- Run the skill quick validator for both skill directories when available.
- Run repository checks relevant to the changed Markdown files, including `git diff --check`.

## Risks and open decisions

- The project has no current Supabase configuration, so the Supabase skill must avoid inventing schema, credentials, or package setup.
