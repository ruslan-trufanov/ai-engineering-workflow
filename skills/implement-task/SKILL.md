---
name: implement-task
description: "Implement only an explicitly approved atomic production task with the Developer agent; never pick an ambiguous task."
---
# Implement Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit work item ID, approved plan path, or user-supplied exact plan and target. Without a target, confirm the single active item or ask the user to choose.
## Preconditions
Native Developer available. Exact plan and profile approved, criteria clear, dependencies satisfied, atomic scope validated. Confirm current Git state and base; use the existing approved isolated worktree or establish one only after approval. A test-only task belongs to test-task, not this skill.
## Steps
Delegate production changes only to Developer in the approved worktree. Provide original request, approved plan, project instructions, acceptance criteria and base. Keep diff within scope; stop if a dependency or unexpected scope change requires a decision. Run relevant safe checks and collect actual evidence; do not write test code.
## Output
Changed paths, base/branch/worktree, implementation summary, actual verification, deviations/blockers and next step. Mark only implementation complete; not READY for delivery. No automatic test, review, commit, push or PR.
