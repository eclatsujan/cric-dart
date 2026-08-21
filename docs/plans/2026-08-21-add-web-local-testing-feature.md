# Add web-based local testing feature

- Date: 2026-08-21
- Status: Complete

## Request

Document browser-based testing and local development support for the Flutter scoreboard application.

## Scope

- Add a dedicated feature document under `docs/features/`.
- Link it from the core feature list.
- Define Flutter Web local run/debug, browser test coverage, responsive checks, offline simulation, mock/provider configuration, and local Supabase integration boundaries.
- Keep browser testing an additional local target; do not replace Android/iOS validation.
- Do not change application code, dependencies, or CI in this documentation task.

## Assumptions

- The current repository already contains Flutter Web platform files.
- SMS verification cannot be completed offline or against production providers during ordinary local tests.
- Local testing should use safe mocks or a local Supabase environment and never committed secrets.

## Affected files

- `docs/features/web-based-local-testing.md`
- `docs/core/feature-list.md`
- `docs/journal/2026-08-21-<time>-add-web-local-testing-feature.md`

## Implementation steps

1. Document local browser development and test workflows. Done.
2. Define test layers, offline/network simulation, and environment boundaries. Done.
3. Link the feature from the core roadmap. Done.
4. Validate Markdown structure, links, whitespace, and the final diff. Done.
5. Record the actual changes and verification in the repository journal. Done.

## Risks and open decisions

- Browser behavior cannot prove all mobile-platform behavior, secure storage behavior, or SMS delivery behavior.
- The project still needs a later decision on browser automation tooling and local Supabase setup.
