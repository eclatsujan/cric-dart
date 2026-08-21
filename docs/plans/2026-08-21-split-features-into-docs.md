# Split roadmap into feature documents

- Date: 2026-08-21
- Status: Complete

## Request

Keep each product feature in its own Markdown document under `docs/features/` and make the core feature list an index.

## Scope

- Create independently trackable feature documents for the roadmap’s core feature areas.
- Link every feature area from `docs/core/feature-list.md`.
- Use a consistent format with priority, status, goal, requirements, acceptance criteria, and dependencies.
- Do not change application code or runtime configuration.

## Completed work

- Added 13 feature documents covering identity, Clubs, cricket setup, scoring, resilience, administration, growth, and expansion.
- Replaced roadmap detail bullets with links to the feature documents.

## Verification

- Confirmed all feature files exist.
- Confirmed 13 feature links are present in the core index.
- Content checks found no trailing whitespace, TODO markers, or placeholder text.
- `git diff --check` passed.

## Open decisions

- Feature status, owners, and implementation sequencing should be refined as each feature receives an implementation plan.
