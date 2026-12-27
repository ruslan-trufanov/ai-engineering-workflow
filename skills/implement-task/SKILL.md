---
name: implement-task
description: "Implement one explicitly authorized execution-ready task; use Developer for production or Test Engineer for a test-only task, and stop if design is needed."
---
# Implement Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task description, accessible work item ID or plan path, and target. Without a target, confirm the single active item or ask the user to choose.
## Preconditions
Apply the contract's Task readiness gate before delegation or mutation. A clear user-authorized task can be implemented directly without Planner. If DESIGN_REQUIRED, explain why and recommend design-work; stop without changes. Confirm Git state, base, authorized scope and profile; require only the relevant native writing role. Use an approved isolated worktree.
## Steps
- Full/production: delegate production changes only to Developer. Provide original request, ready-task handoff or approved plan, project instructions, criteria, checks and base. Do not write tests as a side effect.
- Test-only: read and apply the sibling test-task instructions, delegating only to Test Engineer. Do not invoke Developer or an additional test-writing stage. If the sibling skill is unavailable, stop.
Keep changes within scope; stop on new material risks or expansion. Run relevant safe checks and collect actual evidence.
## Output
Readiness/authorization basis, changed paths, base/branch/worktree, implementation summary, actual verification, deviations/blockers and next step. Mark only the requested implementation complete; not READY for delivery. No automatic review, commit, push or PR.
