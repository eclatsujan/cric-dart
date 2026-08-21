---
name: supabase
description: Integrate Supabase with this Flutter app for authentication, database access, storage, or realtime while preserving secure configuration and testable provider boundaries.
metadata:
  short-description: Integrate Supabase safely in Flutter
---

# Supabase integration

Use this skill when adding or changing Supabase authentication, Postgres queries, storage, realtime, migrations, or Flutter client setup. This repository currently has no Supabase dependency or configured schema, so inspect the requested scope and do not invent project IDs, credentials, tables, or policies.

## Configuration and boundaries

- Keep the Supabase URL and public client key in environment/build configuration, never hard-coded in source or committed local `.env` files.
- Document required safe placeholders in `.env.example` or the project’s chosen configuration mechanism. Treat the anon/public key as client-visible; never ship a service-role key in Flutter.
- Initialize the client once at the application composition boundary and inject a narrow repository/service interface into the rest of the app.
- Keep Supabase SDK types and calls in adapters or repositories. Screens and domain logic should not depend directly on provider-specific query builders.
- Verify the installed Flutter/Dart SDK package API before writing integration code; do not rely on remembered method signatures.

## Authentication

- Prefer Supabase Auth’s server-validated phone OTP flow for production authentication; never generate, print, or verify real OTPs in the client.
- Subscribe to auth-state changes at one lifecycle owner, map them to application state, and avoid duplicate listeners or navigation races.
- Persist sessions using the SDK’s supported mechanism and handle startup restoration, token refresh, expiry, sign-out, and signed-out UI states.
- Do not expose access/refresh tokens in logs, exceptions, analytics, URLs, or user-visible error messages.
- Normalize and validate phone numbers before sending requests, and handle rate limits and retry states without creating duplicate OTP requests.

## Database, RLS, and data safety

- Treat Row Level Security as mandatory for client-accessible tables. Add policies based on `auth.uid()` and verify both allowed and denied paths.
- Use migrations for schema, indexes, constraints, functions, and policies; keep migrations repeatable in a clear order and never make manual dashboard edits the only record of a change.
- Select only required columns, use typed models, validate nullable fields, and handle PostgREST errors explicitly.
- Never use the service-role key from the app. Privileged work belongs in a trusted server-side function or backend with its own authorization checks.
- For storage and realtime, define bucket/channel authorization and lifecycle cleanup explicitly; do not assume a client-visible path is private.

## Verification

- Test repository behavior with fakes or a local Supabase environment where practical; do not make ordinary unit tests depend on a live project.
- Verify migrations and RLS policies with positive and negative authorization cases.
- Run `flutter analyze` and relevant tests after Flutter changes. For database changes, inspect migration SQL and run the project’s local database checks when available.
- Before finishing, check for leaked secrets, hard-coded project URLs, direct SDK usage outside adapters, missing policies, and unhandled auth/session states.

## Scope boundary

This skill guides Supabase integration; it does not authorize creating a remote project, applying production migrations, or sending real authentication messages unless the user explicitly requests and authorizes that operation.
