# Create cricket knowledge skill

- Date: 2026-08-21
- Plan: [plan file](../plans/2026-08-21-create-cricket-knowledge-skill.md)

## Description

Created a repository-local cricket domain skill and knowledge base for the scoreboard application.

## Content

- Added `.agents/skills/cricket/SKILL.md` with cricket-domain invariants and routing guidance.
- Added `.agents/skills/cricket/references/cricket-knowledge-base.md` covering match flow, scoring, innings, wickets, format variation, required product concepts, and match-specific captaincy.
- Modeled captaincy on the match-team participation, including per-match captain changes, acting captain/deputy handling, and audit history.
- Referenced MCC Laws and ICC playing conditions as the authoritative sources for stable rules and format-specific variations.
- Updated the implementation plan to completed status.

## Verification

- Ruby YAML parsing validated the skill frontmatter and required fields.
- Content checks found no trailing whitespace, TODO markers, or placeholder text.
- `git diff --check` passed.
- No Flutter code, dependencies, database schema, credentials, or remote resources were changed.

## Notes

- The bundled skill validator was not rerun because the environment lacks its PyYAML dependency; equivalent frontmatter validation was performed with Ruby YAML parsing.
- Format-specific rules remain ruleset-driven because local, junior, club, ICC, and other competition conditions can differ.
