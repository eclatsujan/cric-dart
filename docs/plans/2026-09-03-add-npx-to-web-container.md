# Add npx to the web container

## Request

Add `npx` to the Docker image used for local Flutter web and Cloudflare Worker preview.

## Scope

- Install Node.js and npm in the Flutter web development image.
- Validate that `node`, `npm`, and `npx` are available during image build.
- Keep the existing Compose workflow and environment forwarding unchanged.

## Affected files

- `Dockerfile`

## Implementation steps

1. Install the Debian/Ubuntu Node.js and npm packages in the development image.
2. Remove package-manager metadata after installation and verify the executables.
3. Run Dockerfile/configuration checks and record the result.

## Verification

```bash
docker compose config
docker build --check .
```

## Risks and open decisions

- Building the image requires network access to the base distribution package repositories.
- The base Flutter image must remain Debian/Ubuntu-compatible for `apt-get`.
