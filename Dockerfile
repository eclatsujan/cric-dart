# Development image only. The browser stays on the host and connects to the
# Flutter web server exposed by Compose.
ARG FLUTTER_IMAGE=ghcr.io/cirruslabs/flutter:stable
FROM ${FLUTTER_IMAGE}

WORKDIR /workspace

ENV PUB_CACHE=/root/.pub-cache

# Wrangler is launched through npx for the local Cloudflare Worker preview.
RUN apt-get update \
    && apt-get install -y --no-install-recommends nodejs npm \
    && node --version \
    && npm --version \
    && npx --version \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 8080

CMD ["flutter", "run", "-d", "web-server", "--web-hostname", "0.0.0.0", "--web-port", "8080"]
