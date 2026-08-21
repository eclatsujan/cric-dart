# Fix nullable score cast

- Date: 2026-08-21
- Plan: [fix-null-score-cast.md](../plans/2026-08-21-fix-null-score-cast.md)

## Description

Prevented fixture scoring from crashing when Supabase returns nullable or numeric JSON values for ruleset and score fields.

## Content

- Added safe map and integer conversion helpers in `SupabaseMatchRepository`.
- Applied fallback values to over limits, wicket limits, score totals, legal balls, and delivery sequence.

## Verification

- `flutter analyze` — passed.
- `flutter test` — passed; all 9 tests passed.
- `git diff --check` — passed.

## Notes

- If the error persists, the complete Flutter exception stack trace and the screen/action that triggers it will identify any remaining non-score cast.
