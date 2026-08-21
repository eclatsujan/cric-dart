# Split roadmap into feature documents

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-split-features-into-docs.md)

## Description

Split the product roadmap into independently trackable feature documents and converted the core feature list into an index.

## Content

- Added 13 files under `docs/features/` for authentication, Club registration, membership, teams, fixtures, captaincy, live scoring, scorecards, offline sync, runtime configuration/fallback, Super Admin, Club growth, and platform expansion.
- Updated `docs/core/feature-list.md` so each roadmap area links to its feature document.
- Kept feature documents consistent with priority, status, goal, requirements, acceptance criteria, and dependencies.

## Verification

- Confirmed all 13 feature documents exist.
- Confirmed 13 feature links are present in the core index.
- Content checks found no trailing whitespace, TODO markers, or placeholder text.
- `git diff --check` passed.
- No Flutter code, dependencies, Supabase schema, credentials, or remote services were changed.

## Notes

- Feature documents are product specifications; implementation should create a focused plan and journal entry for each feature as it is built.
