# Add local Cloudflare Pages deployment

## Request

Add a local deployment workflow for the Flutter web application that mirrors the Cloudflare Pages static-hosting path.

## Scope

- Build the Flutter web bundle locally with configurable public Supabase settings.
- Serve the generated `build/web` directory through Wrangler Pages dev.
- Document the commands and safe local configuration alongside the existing Docker development path.
- Keep production Cloudflare credentials out of local files and the repository.

## Assumptions

- Local deployment means a local Cloudflare Pages-style preview, not a remote Pages upload.
- Wrangler is available through `npx`; no global installation is required.
- The default local mode remains mock authentication so the preview works without secrets.

## Affected files

- `scripts/deploy-web-local.sh`
- `.env.example`
- `.gitignore`
- `README.md`

## Implementation steps

1. Add a strict shell script that builds `build/web` and starts Wrangler Pages dev.
2. Pass public Flutter configuration through environment variables with safe mock defaults.
3. Ignore local Wrangler state and document local preview usage and Supabase redirect setup.
4. Verify shell syntax, diff formatting, and—when available—Flutter build and local preview commands.
5. Record the completed changes in the repository journal.

## Verification

```bash
bash -n scripts/deploy-web-local.sh
git diff --check
flutter build web --release --base-href=/ --dart-define=AUTH_MODE=mock --dart-define=APP_ENV=local
```

## Risks and open decisions

- `npx wrangler pages dev` may need network access the first time it downloads Wrangler.
- Supabase local authentication requires the local preview origin to be included in Supabase Auth URL configuration.
- The local preview uses mock mode by default and must be explicitly switched to Supabase for backend testing.
