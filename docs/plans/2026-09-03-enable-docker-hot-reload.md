# Enable Docker Flutter hot reload

- Date: 2026-09-03
- Request: Keep Flutter hot reload available while running the web app in Docker.
- Scope: Compose terminal behavior and local-development documentation.
- Assumption: Host Chrome continues to browse the exposed web-server port.

## Changes

1. Keep the Compose service interactive with TTY and stdin enabled.
2. Document the `r` hot-reload and `R` full-restart controls.

## Verification

- `git diff --check`
- `docker compose config` if Docker is available.

## Risks

- Hot reload depends on Flutter’s file watcher and may require `R` after
  dependency, platform, or configuration changes.
