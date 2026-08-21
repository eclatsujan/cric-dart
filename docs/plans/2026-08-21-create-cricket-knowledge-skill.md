# Create cricket knowledge skill

- Date: 2026-08-21
- Status: Complete

## Request

Create a repository-local cricket knowledge skill for the scoreboard application, covering what happens during cricket matches, required concepts, and match-specific captaincy.

## Scope

- Add `.agents/skills/cricket/SKILL.md` as the discoverable entrypoint.
- Add a focused cricket knowledge-base reference with match lifecycle, scoring, innings, dismissals, roles, format variation, and product data requirements.
- Model a player’s captaincy as a match-level assignment, allowing different captains for different matches and a deputy when needed.
- Base stable rules on MCC Laws and format-specific variation on current ICC playing conditions.
- Do not change Flutter code, database schema, or remote cricket/Supabase data in this task.

## Assumptions

- The first product format is grassroots cricket, but the model should not hard-code one format or competition’s playing conditions.
- A club roster and a match squad are different concepts.
- A captain can be selected per match from the nominated squad; the club may retain a separate default/preferred captain as metadata only.

## Affected files

- `.agents/skills/cricket/SKILL.md`
- `.agents/skills/cricket/references/cricket-knowledge-base.md`
- `docs/journal/2026-08-21-<time>-create-cricket-knowledge-skill.md`

## Implementation steps

1. Write the cricket skill entrypoint and route detailed rules to the reference. Done.
2. Write the knowledge base using authoritative MCC and ICC sources, distinguishing Laws from competition playing conditions. Done.
3. Add explicit data and workflow guidance for player roles and match-specific captain changes. Done.
4. Validate frontmatter, links, whitespace, and the final diff. Done.
5. Record the actual changes and verification in the repository journal. Done.

## Risks and open decisions

- Cricket rules vary by format, competition, age group, and local agreement; the skill must require a `competition_ruleset` or equivalent before enforcing format-specific rules.
- The exact club, team, match, and score schema remains an implementation decision for a later feature plan.
