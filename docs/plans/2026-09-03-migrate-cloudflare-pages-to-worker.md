# Migrate Cloudflare hosting from Pages to Workers

## Request

Use a Cloudflare Worker with Workers Static Assets instead of Cloudflare Pages for the Flutter web application.

## Scope

- Add Wrangler Worker configuration for the generated Flutter `build/web` bundle.
- Preserve SPA route fallback through Workers Static Assets.
- Run local previews with `wrangler dev`.
- Deploy production builds with `wrangler deploy` from GitHub Actions.
- Keep the Worker name and credentials environment-driven.

## Assumptions

- The Worker serves the Flutter bundle as static assets and does not yet need application API routes.
- The existing production build and Supabase browser configuration remain unchanged.
- Cloudflare API credentials are already intended to be GitHub Actions secrets.

## Affected files

- `wrangler.toml`
- `cloudflare/worker.js`
- `scripts/deploy-web-local.sh`
- `.github/workflows/deploy-web.yml`
- `README.md`
- `.env.example`

## Implementation steps

1. Configure Workers Static Assets with SPA fallback and a minimal Worker fetch handler.
2. Switch local serving from `wrangler pages dev` to `wrangler dev`.
3. Switch CI deployment from `wrangler pages deploy` to `wrangler deploy`.
4. Document Worker-specific variables and commands.
5. Verify configuration syntax, shell validation, and repository diff formatting; run Flutter checks when the SDK is available.
6. Record the completed changes in the repository journal.

## Verification

```bash
bash -n scripts/deploy-web-local.sh
git diff --check
flutter analyze
flutter test
flutter build web --release --base-href=/ --dart-define=AUTH_MODE=mock --dart-define=APP_ENV=local
```

## Risks and open decisions

- Wrangler must be able to download its package through `npx` on first use.
- A Cloudflare Worker name and API token/account ID are required for remote deployment.
- Supabase Auth redirect URLs must include the Worker hostname and local preview origin.
