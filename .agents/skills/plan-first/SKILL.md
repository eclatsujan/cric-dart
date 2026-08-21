---
name: plan-first
description: Plan every repository change before implementation, record the plan in Markdown, and hand the completed work to the repository journal workflow. Use before code, configuration, dependency, or documentation changes.
metadata:
  short-description: Plan repository changes before acting
---

# Plan first

Use this skill before making any repository change, whether or not the user explicitly asks for a plan.

1. Inspect the relevant files, project instructions, package scripts, and existing plans or journals.
2. For a feature-sized change, create `docs/features/<short-slug>.md` first using `docs/features/_template.md`. Use the feature document as the canonical product and implementation plan.
3. For smaller non-feature changes, create `docs/plans/YYYY-MM-DD-<short-slug>.md` before editing implementation files. Use the current local date.
4. Include the request, scope, assumptions, affected files, implementation steps, verification commands, and risks or open decisions. Feature documents must also include goals, non-goals, requirements, acceptance criteria, rollout, and open decisions.
5. Keep the plan factual and concise. Do not claim a change is complete in the plan.
6. Execute the plan, adapting it when inspection or verification reveals a necessary change. Update the plan with deviations.
7. After implementation and verification, hand the plan path and the actual diff summary to `$repo-change-journal` so the work is recorded.

Do not skip the plan because a change appears small. For read-only explanations with no repository mutation, a plan file is unnecessary.
