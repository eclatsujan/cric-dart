# Add local environment configuration templates

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-add-env-configuration.md)

## Description

Added safe local environment templates for Supabase bootstrap configuration.

## Content

- Added ignored `.env` with mock-default local values and blank Supabase fields.
- Added tracked `.env.example` with safe Supabase URL/publishable-key placeholders.
- Updated `.gitignore` to ignore local `.env` files while allowing `.env.example`.
- Documented the current `--dart-define` invocation because Flutter does not automatically parse `.env` files.
- Updated the runtime configuration documentation with local environment guidance.

## Verification

- `git check-ignore -v .env` confirmed the local file is ignored.
- Confirmed `.env.example` remains trackable.
- Confirmed both templates exist and contain no real credentials.
- `git diff --check` passed.

## Notes

- No actual Supabase URL, publishable key, service-role key, SMS provider credential, or signing key was supplied or committed.
- The local `.env` file is intentionally not included in Git status.
