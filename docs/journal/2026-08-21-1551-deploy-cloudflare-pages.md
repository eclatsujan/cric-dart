# Prepare Flutter web deployment to Cloudflare Pages

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-deploy-cloudflare-pages.md)

## Description

Prepared the Flutter web application for a production-configured Cloudflare Pages deployment through GitHub Actions.

## Content

- Added `.github/workflows/deploy-web.yml` to run Flutter analysis, tests, and a production web build, then deploy `build/web` to Cloudflare Pages on pushes to `main`.
- Added `APP_ENV` parsing and production validation so production builds cannot silently use mock providers.
- Documented required GitHub variables, secrets, and Cloudflare deployment behavior in `README.md` and `.env.example`.
- Added the deployment plan under `docs/plans/`.

## Verification

- `dart format ...` — passed.
- `git diff --check` — passed.
- `flutter analyze` — passed.
- Production-mode `flutter build web --release` with non-secret placeholder Supabase values — passed.
- `flutter test` — not passing because the existing compact Fixtures-to-scoring test reports a 28-pixel bottom `RenderFlex` overflow.

## Notes

- No remote Cloudflare deployment was performed because this workspace has no Cloudflare API token/account ID or GitHub CLI authentication.
- The deployment workflow intentionally requires production Supabase and Cloudflare configuration before it can deploy.
- Existing unrelated worktree changes were preserved.
