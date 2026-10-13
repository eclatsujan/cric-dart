# Dockerized Flutter web development

- Date: 2026-09-03
- Status: Completed

## Request

Provide a Docker workflow for running this Flutter project while using Chrome installed on the host for browser testing.

## Scope

- Add a development Docker image with the Flutter SDK.
- Add a Compose service that serves Flutter web on a host-accessible port.
- Keep mock authentication as the default and allow public Supabase Dart defines through environment variables.
- Document the commands for starting the container and opening the app in host Chrome.

## Assumptions

- Host Chrome should connect to the container's Flutter web server through `localhost`; Chrome itself does not run in Docker.
- This is for local development and browser testing, not a production deployment image.
- The repository's existing `.env` convention is used for optional local values.

## Affected files

- `Dockerfile`
- `compose.yaml`
- `.dockerignore`
- `README.md`
- `docs/features/web-based-local-testing.md`

## Implementation steps

1. Create a Flutter development image with a non-root working directory and Pub cache support.
2. Configure Compose to mount the repository, persist dependency caches, expose port 8080, and pass safe runtime defines.
3. Add Docker ignore rules for generated and local-only files.
4. Document mock and Supabase-mode startup plus host Chrome testing.

## Verification

- `docker compose config` passed.
- `git diff --check` passed.
- `docker compose build` reached the GHCR Flutter image metadata request but was canceled after it stalled; the local sandbox could not complete the base-image pull.
- `flutter analyze` and `flutter test` were not run because Flutter is not installed on the host.

## Risks and open decisions

- Flutter SDK image tags can change over time; use a stable major-version tag that can be overridden with `FLUTTER_IMAGE`.
- Hot reload through a browser served by `flutter run -d web-server` depends on the mounted source and Flutter web tooling; host Chrome is intentionally outside the container.
