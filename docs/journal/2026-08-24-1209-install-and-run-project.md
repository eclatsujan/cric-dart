# Install and run the Flutter project

- Date: 2026-08-24
- Plan: [plan file](../plans/2026-08-24-install-and-run-project.md)

## Description

Installed the Flutter toolchain and project dependencies, verified the Flutter application, and launched it locally in Chrome with mock providers.

## Content

- Installed Flutter 3.47.1 and Dart 3.13.1 through Homebrew.
- Restored project packages with `flutter pub get`.
- Accepted Flutter's automatic `analysis_options.yaml` migration, which excludes generated build and platform directories from analyzer traversal.
- Refreshed six SDK-pinned transitive packages in `pubspec.lock`: `characters`, `matcher`, `material_color_utilities`, `meta`, `test_api`, and `vector_math`.
- Fixed a fixture creation dialog crash by retaining the optional venue as dialog state instead of disposing a `TextEditingController` before the dialog exit transition completed.
- Added widget regression coverage that opens the fixture dialog, enters a venue, creates the match, and checks for lifecycle errors.
- Launched `lib/main.dart` in Google Chrome using the default mock authentication, Club, and match repositories; no Supabase credentials or populated environment file were used.

## Verification

- `flutter --version` reported Flutter 3.47.1 stable with Dart 3.13.1.
- `flutter doctor -v` passed for Flutter, Xcode, Chrome, connected targets, and network resources. The Android SDK is not installed, which does not block the Chrome target.
- `flutter pub get` completed successfully.
- `flutter test test/match_scoring_screen_test.dart` passed all 3 targeted widget tests.
- `flutter analyze` passed with no issues after the runtime fix.
- `flutter test` passed all 18 tests after the runtime fix.
- The first `flutter run -d chrome` exposed the fixture dialog controller lifecycle crash; the corrected run connected to the Chrome debug service, started from `main()`, and remained active without that exception.
- `git diff --check` passed before and after the final documentation updates.

## Notes

- The Chrome debug run was intentionally left active for local use.
- Native Android execution requires a separate Android SDK installation; it was not needed for this requested web smoke run.
- The implementation plan was extended after the first smoke run to fix and cover the runtime lifecycle defect that it revealed.
