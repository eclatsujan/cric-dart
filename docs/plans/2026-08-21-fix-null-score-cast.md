# Fix nullable score cast

- Date: 2026-08-21
- Request: Fix the runtime `Null is not a subtype of int` error in fixture scoring.
- Scope: Harden Supabase score/ruleset JSON decoding without changing scoring behavior.

## Affected files

- `lib/services/supabase_match_repository.dart`

## Implementation

Decode numeric database values through safe fallback helpers so `null` and JSON `num` values cannot crash score loading or delivery recording.

## Verification

- `flutter analyze`
- `flutter test`
- `git diff --check`
