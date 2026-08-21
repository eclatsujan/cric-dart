# Fix scoring overflow and lifecycle assertion

- Date: 2026-08-21
- Plan: [2026-08-21-fix-scoring-layout-lifecycle.md](../plans/2026-08-21-fix-scoring-layout-lifecycle.md)

## Description

Hardened the scoring route for the actual 11-player roster size and stabilized the authentication shell transition associated with the reported inherited-element assertion.

## Content

- Expanded the mock scoring teams to 11 players each so widget coverage matches the Supabase seed data.
- Added a persistent `AuthGate` under `MaterialApp` so login/logout content changes do not replace `MaterialApp.home` during an active route transition.
- Kept the bounded player dropdown menu and covered opening it with the 11-player test roster.

## Verification

- `flutter analyze` passed.
- `flutter test` passed: 13 tests.
- `git diff --check` passed.

## Notes

- The exact runtime stack trace was not available, but the scoring route and 11-player dropdown interaction pass without the reported exceptions in widget tests.
