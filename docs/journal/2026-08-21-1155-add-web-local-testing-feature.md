# Add web-based local testing feature

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-add-web-local-testing-feature.md)

## Description

Added a feature specification for browser-based Flutter local development and testing.

## Content

- Added `docs/features/web-based-local-testing.md` with local Flutter Web workflow, test layers, browser smoke journeys, responsive checks, offline/network simulation, mock/local/remote service modes, and device-testing boundaries.
- Linked the new feature from `docs/core/feature-list.md`.
- Updated the implementation plan to completed status.

## Verification

- Confirmed the feature document and its dependency links exist.
- Confirmed the core feature index links to the new feature.
- Content checks found no trailing whitespace, TODO markers, or placeholder text.
- `git diff --check` passed.
- No Flutter code, dependencies, test tooling, Supabase schema, credentials, or remote services were changed.

## Notes

- Browser testing is specified as an additional local target; native Android/iOS verification remains required for platform-specific behavior.
- Browser automation tooling and local Supabase setup remain open implementation decisions.
