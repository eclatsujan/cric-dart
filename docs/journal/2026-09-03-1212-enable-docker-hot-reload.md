# Enable Docker Flutter hot reload

- Date: 2026-09-03
- Plan: [hot reload plan](../plans/2026-09-03-enable-docker-hot-reload.md)

## Description

Enabled interactive Flutter controls for the Docker web development server
and documented the local hot-reload workflow.

## Content

- Enabled `stdin_open` and `tty` for the `flutter-web` Compose service.
- Documented `r` for hot reload and `R` for a full restart.

## Verification

- `git diff --check` — passed.
- `docker compose config` — passed.

## Notes

- Host Chrome still connects to the exposed web-server port.
- Dependency and runtime configuration changes may require a full restart.
