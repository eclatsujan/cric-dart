# Add local Cloudflare Pages deployment

- Date: 2026-09-03
- Plan: [plan file](../plans/2026-09-03-add-local-cloudflare-deployment.md)

## Description

Added a local Cloudflare Pages-style preview for the Flutter web application.

## Content

- Added [`scripts/deploy-web-local.sh`](../../scripts/deploy-web-local.sh), which validates configuration, builds `build/web`, and serves it with Wrangler Pages dev on a configurable local port.
- Kept mock authentication as the default and added explicit Supabase configuration checks for Supabase or production mode.
- Added `.wrangler/` to `.gitignore`.
- Documented local Cloudflare preview and local Supabase testing commands in `README.md`.

## Verification

- `bash -n scripts/deploy-web-local.sh` — passed.
- Invalid `AUTH_MODE` validation — passed.
- `git diff --check` — passed.
- Flutter build — not run: `flutter` is not installed or available on `PATH` in this environment.

## Notes

- This provides a local preview only; it does not upload to a Cloudflare account.
- Existing unrelated worktree changes were preserved.
