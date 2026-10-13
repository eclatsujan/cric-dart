# Fix local Wrangler runtime detection

## Request

Fix the local Worker deployment script when `npx` is unavailable.

## Scope

- Detect supported local Wrangler launchers without hard-coding machine paths.
- Keep the existing Wrangler Worker deployment behavior unchanged.
- Report an actionable setup error when no JavaScript package runner is available.

## Affected files

- `scripts/deploy-web-local.sh`
- `README.md`

## Implementation steps

1. Prefer `npx`, then a global `wrangler`, then `bunx`.
2. Add a clear error for environments without a supported launcher.
3. Document the runtime requirement and alternatives.
4. Verify shell syntax, validation behavior, and diff formatting.
5. Record the completed change in the repository journal.

## Verification

```bash
bash -n scripts/deploy-web-local.sh
AUTH_MODE=invalid bash scripts/deploy-web-local.sh
git diff --check
```

## Risks and open decisions

- The selected launcher may need network access to download Wrangler the first time.
- Flutter must still be installed separately to produce `build/web`.
