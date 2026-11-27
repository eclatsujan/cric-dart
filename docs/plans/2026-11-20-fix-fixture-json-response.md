# Fix fixture JSON response decoding

- Date: 2026-11-20

## Request

Fix fixture creation failing in the Flutter web app with a `_JsonMap` to
`List<Object?>` type error.

## Scope

- Normalize Supabase collection responses before mapping teams, matches, and
  team players.
- Preserve the existing repository interfaces and mock behavior.
- Add focused regression coverage for collection response decoding.

## Assumptions

- The failure occurs at the Supabase adapter boundary during fixture reload.
- Supabase collection endpoints normally return arrays; a single object should
  be treated as a one-row collection for resilient web behavior.
- No schema or policy change is required.

## Affected files

- `lib/services/supabase_match_repository.dart`
- `test/supabase_match_repository_test.dart`

## Implementation steps

1. Add a typed response-normalization helper in the Supabase match repository.
2. Use it for collection queries involved in fixture creation and scoring.
3. Add regression tests covering list and single-object JSON shapes.
4. Run analyzer and the focused/full test suite where the available Flutter
   environment permits.

## Verification commands

- `flutter analyze`
- `flutter test test/supabase_match_repository_test.dart`
- `flutter test`

## Risks or open decisions

- A single-object response for a collection may indicate an upstream API or
  proxy issue; accepting it avoids a client crash while preserving the row.
