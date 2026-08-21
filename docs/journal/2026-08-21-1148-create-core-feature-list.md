# Create core feature list and resilient authentication architecture

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-create-core-feature-list.md)

## Description

Added the core product feature roadmap and documented resilient mobile authentication/runtime configuration requirements for the cricket scoreboard application.

## Content

- Added `docs/core/feature-list.md` with product boundaries, roles, P0/P1/P2 features, permissions, and acceptance criteria.
- Added `docs/core/authentication-and-runtime-configuration.md` covering Supabase SMS as primary authentication, server-side SMS fallback, normal-user Club registration, offline boundaries, sync queues, runtime config caching, cache busting, and security boundaries.
- Defined Club as an organization and Club creation as an authorized post-verification action by a normal user.
- Defined server-controlled provider selection and configuration so the mobile client does not become the source of truth for auth policy or fallback routing.
- Updated the implementation plan to completed status.

## Verification

- Confirmed both core documents exist and are non-empty.
- Confirmed the cricket knowledge-base link target exists.
- Content checks found no trailing whitespace, TODO markers, or placeholder text.
- `git diff --check` passed.
- No Flutter code, dependencies, Supabase schema, credentials, or remote services were changed.

## Notes

- SMS verification and new account/Club registration remain online-only; cached sessions support bounded offline access but do not bypass authorization.
- The fallback SMS vendor, trusted server runtime, signing mechanism, and offline conflict policy remain open implementation decisions.
