# Add npx to the web container

- Date: 2026-09-03
- Plan: [plan file](../plans/2026-09-03-add-npx-to-web-container.md)

## Description

Updated the local Flutter web container so the Wrangler-based Cloudflare Worker preview can run inside Docker.

## Content

- Added Node.js and npm to `Dockerfile`.
- Verified `node`, `npm`, and `npx` during the image build step.
- Removed apt package metadata after installation to keep the image smaller.

## Verification

- `docker compose config` — passed.
- `docker build --check .` — passed with no warnings.
- `git diff --check` — passed.

## Notes

- The Docker image build requires access to the base image and Debian/Ubuntu package repositories.
- Existing unrelated worktree changes were preserved.
