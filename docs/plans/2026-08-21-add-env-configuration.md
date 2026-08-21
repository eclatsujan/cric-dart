# Add local environment configuration templates

- Date: 2026-08-21
- Status: Complete

## Request

Create a local `.env` file for essential Supabase configuration while keeping secrets out of version control.

## Scope

- Add a local-only `.env` template with the auth mode and Supabase bootstrap variables.
- Add a tracked `.env.example` with safe placeholders and comments.
- Update `.gitignore` to ignore local environment files while allowing `.env.example`.
- Document that Flutter currently receives these values through `--dart-define`; `.env` is a source template and is not parsed automatically by the app.
- Do not invent or populate real Supabase credentials.

## Assumptions

- The Supabase URL and publishable key are public bootstrap configuration, not privileged secrets.
- Service-role keys, SMS provider credentials, signing keys, and other private secrets must remain on trusted server infrastructure and must not be added to this Flutter `.env`.

## Affected files

- `.env`
- `.env.example`
- `.gitignore`
- `docs/core/authentication-and-runtime-configuration.md`
- `docs/journal/2026-08-21-<time>-add-env-configuration.md`

## Implementation steps

1. Create ignored local and tracked example environment templates. Done.
2. Update the runtime configuration documentation with the current Flutter invocation. Done.
3. Validate ignore behavior, placeholders, and whitespace. Done.
4. Record the actual change in the repository journal. Done.

## Risks and open decisions

- Flutter does not automatically load `.env`; a later helper or configuration loader may be added if the team wants `.env`-driven commands.
- Real Supabase values must be supplied locally by the developer or deployment system.
