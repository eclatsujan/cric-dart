# Migrate Cloudflare hosting to a Worker

- Date: 2026-09-03
- Plan: [plan file](../plans/2026-09-03-migrate-cloudflare-pages-to-worker.md)

## Description

Replaced the Cloudflare Pages deployment path with a Cloudflare Worker using Workers Static Assets.

## Content

- Added `wrangler.toml` with `build/web` as the asset directory and SPA fallback handling.
- Added a minimal `cloudflare/worker.js` asset-forwarding Worker.
- Changed local deployment to use `npx wrangler@4 dev`.
- Changed GitHub Actions production deployment to use `npx wrangler@4 deploy` and `CLOUDFLARE_WORKER_NAME`.
- Updated `.env.example` and `README.md` for Worker configuration.

## Verification

- `bash -n scripts/deploy-web-local.sh` — passed.
- `node --check cloudflare/worker.js` — passed.
- Invalid `AUTH_MODE` validation — passed.
- `git diff --check` — passed.
- Flutter analyze, tests, and build — not run: `flutter` is unavailable on `PATH`.

## Notes

- The previous Pages plan and journal remain as historical records.
- Existing unrelated worktree changes were preserved.
