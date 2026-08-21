---
name: dart
description: Build and maintain Dart and Flutter code in this repository, including screens, services, state management, async flows, and tests.
metadata:
  short-description: Work consistently in Dart and Flutter
---

# Dart and Flutter

Use this skill for Dart or Flutter changes in this repository. The app is a Flutter mobile authentication app using Provider and SharedPreferences; preserve those conventions unless the user asks for an architectural change.

## Project conventions

- Keep UI in `lib/screens/`, reusable application behavior in `lib/services/`, and keep widgets focused on presentation and user interaction.
- Prefer small, named methods and immutable widget configuration. Use `const` constructors and literals where they are valid.
- Keep authentication, persistence, networking, and other side effects out of widgets. Expose explicit service methods and observable state to the UI.
- Preserve the existing Provider/`ChangeNotifier` composition unless there is a clear reason to introduce another state-management system.
- Do not put secrets, tokens, or environment-specific endpoints in Dart source. Read runtime configuration at the composition boundary and inject it into services.

## Async and state

- Model loading, success, empty, and error states explicitly when a screen depends on asynchronous work.
- Guard state updates after awaited operations when a widget or service can be disposed or superseded.
- Surface actionable errors to the UI while logging only safe diagnostic context; never log OTPs, credentials, access tokens, or personal data.
- Treat persisted authentication state as untrusted input. Validate it and keep logout behavior complete and deterministic.

## Implementation and verification

- Follow the analyzer and lints in `analysis_options.yaml`; avoid broad lint suppressions.
- Prefer typed domain models over `Map<String, dynamic>` crossing service boundaries.
- Add or update widget/unit tests for changed behavior, especially navigation, authentication transitions, persistence, and error paths.
- Verify with `flutter analyze` and the narrowest relevant `flutter test` command; run the full test suite for cross-cutting changes.
- Keep platform-specific code isolated and avoid changing generated Flutter files manually.

## Boundaries

Do not turn this skill into a generic Dart tutorial. For provider-specific integration, use the provider’s adapter guidance and keep the rest of the app dependent on a small application-facing interface.
