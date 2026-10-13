# Fix local Wrangler runtime detection

- Date: 2026-09-03
- Plan: [plan file](../plans/2026-09-03-fix-local-wrangler-runtime.md)

## Description

Made local Cloudflare Worker preview startup resilient when `npx` is not available on the shell `PATH`.

## Content

- Updated `scripts/deploy-web-local.sh` to use `npx`, global `wrangler`, or `bunx` in that order.
- Added an actionable error explaining the required JavaScript runtime when no supported launcher exists.
- Updated `README.md` with the Node.js/npm or Bun requirement.

## Verification

- `bash -n scripts/deploy-web-local.sh` — passed.
- Invalid `AUTH_MODE` validation — passed.
- `git diff --check` — passed.
- Full local deployment — not run: Flutter is unavailable on `PATH` in the execution environment.

## Notes

- The user's shell must expose at least one supported launcher on `PATH`.
- Existing unrelated worktree changes were preserved.
