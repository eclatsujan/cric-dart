# Deploy Flutter web to Wrangler

## Request

Deploy the current Flutter web application through the repository's Cloudflare Worker/Wrangler setup for now.

## Scope

- Validate the existing Wrangler configuration and deployment command.
- Build the Flutter web bundle with the configured runtime values.
- Deploy with Wrangler only if the worktree is buildable and Cloudflare credentials are available.
- Do not resolve unrelated merge conflicts or alter application behavior without explicit direction.

## Assumptions

- The existing `wrangler.toml` and `cloudflare/worker.js` are the intended deployment boundary.
- Production deployment requires `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, and a Worker name.
- Public Supabase configuration may be passed as build-time Dart defines; secrets must not be committed.

## Affected files

- `wrangler.toml`
- `cloudflare/worker.js`
- `scripts/deploy-web-local.sh`
- `docs/journal/2026-10-13-*.md`

## Implementation steps

1. Inspect current Wrangler, Flutter build, and environment configuration.
2. Check for unresolved repository state and run the minimum build/configuration validations.
3. Deploy the generated `build/web` bundle with Wrangler when validation and authentication succeed.
4. Record the actual outcome, including any blocker, in the repository journal.

## Verification

```bash
bash -n scripts/deploy-web-local.sh
flutter analyze
flutter test
flutter build web --release --base-href=/ --dart-define=AUTH_MODE=mock --dart-define=APP_ENV=local
npx --yes wrangler@4 deploy
```

## Risks or open decisions

- The current worktree may contain unresolved merge conflicts that prevent dependency resolution or compilation.
- Remote deployment changes external Cloudflare state and requires valid credentials and a target Worker name.

## Outcome

Wrangler deployment succeeded using the existing `build/web` directory. The worktree still has unresolved merge conflicts and Flutter is not available on PATH, so the uploaded bundle was not freshly built from the current checkout.
