# Create core feature list and resilient authentication architecture

- Date: 2026-08-21
- Status: Complete

## Request

Create a proper feature list in the documentation core area and define mobile SMS authentication, normal-user club registration, Supabase SMS verification with a flexible fallback, offline support, and server/client configuration caching and invalidation.

## Scope

- Add a `docs/core/` documentation area.
- Add a prioritized feature list for the cricket scoreboard product.
- Document user roles, club registration, authentication flows, offline boundaries, provider fallback, and runtime configuration lifecycle.
- Keep the design provider-agnostic at the application boundary while using Supabase Auth SMS as the primary implementation.
- Do not change Flutter code, dependencies, Supabase schema, credentials, or remote services in this documentation task.

## Assumptions

- A normal verified user creates or joins a Club; Club is an organization, not a global user type.
- Super Admin manages the entire platform; Club Admin manages only their Club.
- SMS verification requires network access. Offline mode supports cached authenticated access and queued safe work, not new verification.
- Provider selection and fallback policy are controlled by server configuration; clients cache signed/versioned configuration for offline startup.

## Affected files

- `docs/core/feature-list.md`
- `docs/core/authentication-and-runtime-configuration.md`
- `docs/journal/2026-08-21-<time>-create-core-feature-list.md`

## Implementation steps

1. Define the product roles and prioritized feature roadmap. Done.
2. Define authentication, club registration, fallback, offline, and configuration requirements. Done.
3. Document security boundaries, synchronization states, and acceptance criteria. Done.
4. Validate Markdown structure, links, whitespace, and the final diff. Done.
5. Record the actual changes and verification in the repository journal. Done.

## Risks and open decisions

- An SMS provider fallback must be implemented server-side to avoid exposing provider credentials and to keep mobile clients independent of vendor choice.
- Offline writes require conflict policy and idempotency; the first release should limit offline mutations to explicitly safe operations.
- The final Supabase schema, backend deployment target, SMS fallback vendor, and configuration signing mechanism require a later implementation decision.
