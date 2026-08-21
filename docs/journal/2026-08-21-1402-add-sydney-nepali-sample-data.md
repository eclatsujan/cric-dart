# Add Sydney Nepali sample data

- Date: 2026-08-21
- Plan: [Add Sydney Nepali sample data](../plans/2026-08-21-add-sydney-nepali-sample-data.md)

## Description

Added synthetic local development data representing a Sydney Nepali community cricket Club and an 11-player roster for testing Club and Player screens.

## Content

- Added `Sydney Nepali Community Cricket Club (Demo)` in the mock repository.
- Added 11 fictional players with Batter, Bowler, All-rounder, and Wicketkeeper roles.
- Added explicit documentation that the data is synthetic and not an official tournament roster.
- Updated Club and Player feature documentation with the sample-data boundary.

## Verification

- `flutter analyze` — passed.
- `flutter test` — all tests passed.
- `flutter build web` — passed.

## Notes

- Public search confirmed Sydney Nepali community cricket activity and current local club context, but no verified complete public roster was available. The sample avoids using real player identities or private details.
- Relevant context: [Nepalese Cricket Association of Australia](https://ncaaustralia.com.au/contacts/), [NRC Multicultural Sports Tournament 2026](https://nrc.org.au/), and [Sydney Nepali-origin Marphas Cricket Club](https://www.findglocal.com/AU/Sydney/104239775517932/The-Marphas-Cricket-Club).
