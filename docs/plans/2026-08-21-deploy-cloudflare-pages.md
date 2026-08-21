# Deploy Flutter web to Cloudflare Pages

## Request

Deploy the Flutter web application to Cloudflare Pages with Supabase selected explicitly for production authentication and data access.

## Scope

- Add a repeatable GitHub Actions build and deployment workflow.
- Keep Cloudflare and Supabase credentials outside the repository.
- Make production configuration fail clearly instead of silently using mock providers.
- Document required repository and Cloudflare setup.
- Verify analysis, tests, and the release web build locally.

## Assumptions

- The repository is hosted on GitHub.
- Cloudflare Pages will receive the prebuilt `build/web` directory through Wrangler.
- Supabase remains the backend; Cloudflare hosts only the static Flutter web output.
- Public Supabase URL and publishable key may be embedded in the browser build; privileged keys may not.

## Affected files

- `lib/config/app_config.dart`
- `.env.example`
- `.github/workflows/deploy-web.yml`
- `README.md`
- `docs/features/runtime-config-and-provider-fallback.md`

## Implementation steps

1. Add strict production configuration validation while preserving mock mode for local development.
2. Add a CI workflow that runs Flutter checks, builds with `--dart-define`, and deploys `build/web` to Pages using Wrangler.
3. Add safe configuration and Cloudflare secret documentation.
4. Verify the workflow syntax and run Flutter analyzer, tests, and release web build.
5. Record the completed repository changes in the change journal.

## Verification

```bash
flutter analyze
flutter test
flutter build web --release --base-href=/ \
  --dart-define=AUTH_MODE=mock
```

The production Supabase build requires real CI-provided `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` values.

## Risks and open decisions

- A Cloudflare API token, account ID, Pages project name, GitHub repository, and production Supabase values are required for an actual remote deployment.
- Supabase Auth redirect allowlists must include the Pages production and preview origins before OTP flows can work in the browser.
- Demo SQL seeds must not be applied to the production Supabase project.
