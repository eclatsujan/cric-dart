# Add Docker web development workflow

- Date: 2026-09-03
- Plan: [Dockerized Flutter web development](../plans/2026-09-03-add-docker-web-development.md)

## Description

Added a Docker Compose development workflow for running Flutter web in a container while testing in Chrome installed on the host.

## Content

- Added [Dockerfile](../../Dockerfile) based on the configurable Cirrus Labs Flutter image.
- Added [compose.yaml](../../compose.yaml) with port mapping, source and cache volumes, and environment-driven Dart defines.
- Added [.dockerignore](../../.dockerignore) for generated, local, and sensitive files.
- Documented startup, host Chrome access, optional Supabase configuration, alternate ports, and containerized checks in [README.md](../../README.md) and the web testing feature document.

## Verification

- `docker compose config` — passed.
- `git diff --check` — passed.
- `docker compose build` — reached the GHCR Flutter image metadata request but was canceled after it stalled.
- `flutter analyze` / `flutter test` — not run because Flutter is not installed on the host.

## Notes

- Chrome remains outside Docker and should open `http://localhost:8080`.
- The default mode is mock/local and does not require secrets.
