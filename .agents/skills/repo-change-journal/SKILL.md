---
name: repo-change-journal
description: Record repository changes in dated Markdown journal entries with a title, description, actual changes, and verification. Use after any repository mutation and when documenting an existing change.
metadata:
  short-description: Journal every repository change
---

# Repository change journal

Document every repository mutation after the work is complete, including code, configuration, dependency, documentation, and skill changes. Do not create journal entries for read-only inspection or explanations.

1. Read the applicable plan from `docs/plans/` when one exists.
2. Inspect the final diff and verification results. Record only actual changes; never infer or invent work.
3. Create `docs/journal/YYYY-MM-DD-HHmm-<short-slug>.md` using the current local date and time.
4. Use this structure:

   ```md
   # <Title>

   - Date: YYYY-MM-DD
   - Plan: [plan file](../plans/<plan-file>.md)

   ## Description

   <Why the change was made and its scope.>

   ## Content

   - <Actual file or behavior change, with relevant details.>

   ## Verification

   - <Commands run and their outcomes, or “Not run: <reason>”.>

   ## Notes

   - <Decisions, limitations, follow-ups, or “None”.>
   ```

5. Link changed files when useful, using paths relative to the journal entry.
6. If a plan was changed during implementation, mention the deviation in `Notes`.

The journal entry itself is the record for the current session and must not trigger another journal entry; otherwise the workflow would recurse indefinitely.
