# Harden Supabase row decoding

- Date: 2026-11-27

## Request

Make a small reliability improvement after the fixture JSON decoding failure.

## Scope

- Reuse one Supabase row normalizer across club and match repositories.
- Protect the club-loading step that runs before fixture creation.
- Keep unrelated working-tree changes untouched.

## Assumptions

- A single JSON object should be accepted as a one-row collection.
- No schema, policy, or environment changes are needed.

## Affected files

- `lib/services/supabase_rows.dart`
- `lib/services/supabase_match_repository.dart`
- `lib/services/supabase_club_repository.dart`
- `test/supabase_match_repository_test.dart`

## Implementation steps

1. Move the existing normalizer into a shared Supabase adapter utility.
2. Apply it to club and player collection queries.
3. Update the focused tests and run available verification.
4. Record, commit, and push only the focused change.

## Verification commands

- `git diff --check`
- `flutter test test/supabase_match_repository_test.dart`
- `flutter analyze`

## Risks or open decisions

- Flutter is not currently installed locally; Docker verification may be
  unavailable if the Docker daemon is stopped.
