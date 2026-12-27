---
name: work-status
description: "Inspect current engineering progress from explicit project/work item and actual Git evidence, without mutation."
---
# Work Status
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit project/root or task ID/plan; if context is ambiguous, ask. Read existing project-local artifacts or authorized configured tracker, never assume a tracker.
## Preconditions
Target and evidence accessible. Read-only; don't start work, write status, change Git, or invoke mutating tools.
## Steps
Read plan and checkpoints. Reconcile status with actual Git base/worktrees, changed files, test/review evidence and unresolved dependencies. State when approval, verification or actual delivery cannot be established. Flag stale evidence or parallel/unrelated changes.
## Output
Project/task status, completed and pending steps, blockers, next suggested skill/target, and links/paths to relevant plans/results. Do not auto-select or execute next task.
