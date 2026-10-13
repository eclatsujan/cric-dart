# Web-based local development and testing

- Priority: P0
- Status: Planned
- Owner: Engineering

## Goal

Provide a fast browser-based local target for developing and validating the Flutter scoreboard before device testing.

## Local development

- Run the Flutter app in a supported browser with a local development configuration.
- For a reproducible SDK environment, run `docker compose up --build`; the container serves Flutter web on port 8080 and host Chrome opens `http://localhost:8080`.
- Chrome intentionally remains on the host. The container does not need a display server or a browser installation.
- Keep browser-visible configuration limited to safe public bootstrap values; never expose service-role keys, SMS provider secrets, signing keys, or populated local secrets.
- Use mock authentication/SMS behavior by default for UI tests. A real Supabase/local provider path must be explicit and opt-in.
- Make API, Supabase, runtime config, and feature flags injectable so tests can switch between fake, local, and remote adapters.
- Provide visible environment and connectivity indicators so a developer can tell whether the browser is using mock, local, or remote services.

## Test layers

### Unit tests

- Test score calculations, innings transitions, extras, wickets, captain assignment, permissions, config validation, retry policy, and sync conflict handling without a browser or network.
- Test authentication and provider adapters through fakes; never depend on a real SMS delivery in unit tests.

### Flutter widget tests

- Test login, SMS code states, Club registration, role-based UI, match setup, captain changes, live score entry, offline banners, pending sync, errors, and finalized scorecards.
- Inject deterministic services and clock/network state.

### Browser smoke tests

- Start the web app locally and verify the critical journeys: load, sign in mock, create Club, open Club, create match, select captain, enter a score, lose connectivity, restore connectivity, and view the scorecard.
- Check browser refresh and session restoration behavior.
- Run at representative desktop and mobile viewport sizes.

### Device verification

Browser testing is not sufficient for SMS delivery, platform secure storage, push notifications, background sync, camera/media behavior, or native navigation. Validate those separately on Android/iOS.

## Offline and network simulation

- Use browser offline mode or an injectable connectivity service to simulate transitions.
- Verify cached session/read behavior without treating offline state as an authentication bypass.
- Verify scorer events enter the local queue, show pending status, retry idempotently, and surface server revision conflicts.
- Verify SMS verification, Club creation, invitations, role changes, and other security-sensitive actions remain blocked while offline.
- Test stale, expired, malformed, and cache-busted runtime configuration.

## Local service modes

Support three explicit modes:

| Mode | Authentication/SMS | Data | Purpose |
|---|---|---|---|
| Mock | Fake deterministic challenge | In-memory/local fixtures | Fast UI and widget tests |
| Local | Local Supabase or local backend adapters | Local database/storage | Integration and RLS testing |
| Remote development | Development Supabase/project services | Isolated development data | End-to-end verification |

The mode must be selected through injected runtime configuration. Do not infer production access from a browser build flag or silently fall back to a remote project.

## Acceptance criteria

- A developer can run the Flutter app in a browser with deterministic mock authentication and fixture data.
- Critical auth, Club, match setup, captaincy, scoring, offline, and scorecard flows have browser smoke coverage.
- Browser tests can simulate connectivity loss and recovery without changing application business logic.
- No test requires a real SMS code or committed secret.
- Local, mock, and remote development modes are visibly distinguishable and selected by configuration.
- Web test results do not replace required Android/iOS verification for native behavior.

## Suggested local commands

Use the repository’s installed Flutter version and keep commands documented as implementation is added:

```bash
flutter pub get
flutter devices
flutter run -d chrome
flutter analyze
flutter test
```

When running through Docker, keep `docker compose up --build` attached to the
terminal. Edit files normally, then press `r` in that terminal to hot reload
the host browser at `http://localhost:8080`. Press `R` for a full restart when
changing dependencies or runtime configuration.

### Docker with host Chrome

The Docker workflow is intended for developers who want the Flutter SDK and
dependency installation isolated while retaining their normal host Chrome:

```bash
docker compose up --build
```

Then browse to `http://localhost:8080` in Chrome. Compose passes `AUTH_MODE`,
`APP_ENV`, `SUPABASE_URL`, and `SUPABASE_PUBLISHABLE_KEY` as Dart defines;
mock/local mode is the default. Use `WEB_PORT=8081` to select another host
port, for example `WEB_PORT=8081 docker compose up --build`.

Containerized checks can be run with:

```bash
docker compose run --rm --no-deps flutter-web flutter analyze
docker compose run --rm --no-deps flutter-web flutter test
```

When browser automation is introduced, add a separate command for the chosen tool and keep its test data isolated from production or shared development data.

## Dependencies

[Mobile SMS authentication](mobile-sms-authentication.md), [Club registration](club-registration.md), [Match-specific captaincy](match-captaincy.md), [Live scoring](live-scoring.md), [Offline scoring and sync](offline-scoring-and-sync.md), [Runtime configuration and provider fallback](runtime-config-and-provider-fallback.md).

## Open decisions

- Select browser automation tooling and whether it runs locally only or in CI.
- Decide whether local integration uses Supabase CLI/local stack, a fake repository layer, or both.
- Define stable seeded fixtures for Club, player, match, captain change, and score-event scenarios.
