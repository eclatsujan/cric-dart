---
name: environment-driven-architecture
description: Keep repository configuration environment-driven and application architecture infrastructure-agnostic. Use for environment variables, runtime configuration, provider integrations, deployment settings, and code that would otherwise hard-code infrastructure choices.
metadata:
  short-description: Configure through env and isolate providers
---

# Environment-driven architecture

Use this skill whenever a change introduces configuration, an external service, a deployment/runtime assumption, or a provider-specific implementation.

## Configuration rules

- Read configuration from the runtime environment or injected bindings; do not hard-code URLs, credentials, tenant identifiers, ports, model names, vendor IDs, or deployment-specific behavior.
- Keep `.env` local-only. Update `.env.example` with safe placeholders and comments whenever a new setting is required. Never commit secrets, tokens, or populated local environment files.
- Treat `VITE_*` variables as public browser configuration. Never put secrets, private connection strings, signing keys, or privileged feature flags behind a `VITE_*` name.
- Parse and validate configuration at the boundary with a typed schema. Fail clearly for required production settings and provide safe local defaults only when they do not hide a deployment mistake.
- Prefer one config object passed into services over scattered reads from `process.env`, `import.meta.env`, or platform globals.

## Infrastructure boundaries

- Keep domain and application services dependent on interfaces/ports, not Cloudflare, Neon, Vercel, a database driver, an LLM SDK, or another vendor SDK.
- Put provider implementations in adapters and inject them at the runtime composition root.
- Keep provider selection in environment configuration or deployment wiring; changing providers should not require changing domain contracts.
- Use platform bindings where the runtime provides them, but preserve a small adapter interface so local tests can use fakes and another runtime can be supported later.
- Do not add infrastructure-specific behavior to shared contracts merely because the current deployment uses that infrastructure.

## Review checklist

Before finishing, check for hard-coded endpoints, secrets, provider names in domain code, direct SDK imports outside adapters, and missing `.env.example` documentation. Verify the configured and fallback paths with typecheck, tests, and build commands.
