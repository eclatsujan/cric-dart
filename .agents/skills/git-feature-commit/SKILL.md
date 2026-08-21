---
name: git-feature-commit
description: Create one small, focused Git commit after a feature is complete, verified, and journaled. Use at feature completion, never for partial or unrelated work.
metadata:
  short-description: Commit completed features cleanly
---

# Feature completion commit

Apply this skill after a feature’s acceptance criteria pass and its repository journal entry is complete.

1. Confirm the feature document is marked `Complete` and identify its scope and related plan.
2. Run or inspect the feature’s required verification commands. Do not commit knowingly failing or unverified work.
3. Read `git status`, the staged diff, and the unstaged diff. Identify unrelated user changes and leave them untouched.
4. Stage only the files belonging to this feature, including its feature/plan/journal documentation when they are part of the work. Never use a blind `git add -A`.
5. Review the staged diff and check for secrets, generated noise, debug code, and accidental unrelated changes.
6. Create one concise conventional commit, for example `feat(booking): add availability scheduling` or `docs(workflow): add feature planning rules`.
7. Verify the commit with `git status` and `git show --stat --oneline HEAD`.

Safety rules:

- Do not amend existing commits, rewrite history, force-push, or bypass hooks.
- If hooks fail, stop and report the failure; do not use `--no-verify`.
- If the workspace is not a Git repository, report that no commit was possible and leave files unchanged.
- If unrelated changes are mixed into a target file, do not commit that file blindly; isolate the feature change or ask for direction.
- If the user explicitly requests a different commit style, follow that request while keeping the commit focused.

The commit is the final action for the feature. Do not create another journal entry solely for the commit metadata; the existing feature journal records the actual implementation and verification.
