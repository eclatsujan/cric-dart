#!/usr/bin/env bash

set -eu

auth_mode="${AUTH_MODE:-mock}"
app_env="${APP_ENV:-local}"
supabase_url="${SUPABASE_URL:-}"
supabase_publishable_key="${SUPABASE_PUBLISHABLE_KEY:-}"
web_port="${WEB_PORT:-8788}"

case "$auth_mode" in
  mock|supabase) ;;
  *)
    echo "AUTH_MODE must be either mock or supabase." >&2
    exit 1
    ;;
esac

case "$app_env" in
  local|production) ;;
  *)
    echo "APP_ENV must be either local or production." >&2
    exit 1
    ;;
esac

if [ "$auth_mode" = "supabase" ] || [ "$app_env" = "production" ]; then
  if [ -z "$supabase_url" ] || [ -z "$supabase_publishable_key" ]; then
    echo "Supabase mode and production builds require SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY." >&2
    exit 1
  fi
fi

flutter build web --release \
  --base-href=/ \
  --dart-define=AUTH_MODE="$auth_mode" \
  --dart-define=APP_ENV="$app_env" \
  --dart-define=SUPABASE_URL="$supabase_url" \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="$supabase_publishable_key"

if command -v npx >/dev/null 2>&1; then
  exec npx --yes wrangler@4 dev --ip 127.0.0.1 --port "$web_port"
fi

if command -v wrangler >/dev/null 2>&1; then
  exec wrangler dev --ip 127.0.0.1 --port "$web_port"
fi

if command -v bunx >/dev/null 2>&1; then
  exec bunx --bun wrangler dev --ip 127.0.0.1 --port "$web_port"
fi

echo "Wrangler requires npx, a global wrangler command, or bunx on PATH." >&2
echo "Install Node.js/npm or Bun, then run this script again." >&2
exit 1
