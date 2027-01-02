---
name: implement-task
description: "Implement one explicitly authorized execution-ready task using its designated writing role; stop if design is needed."
---
# Implement Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task description, accessible work item ID or plan path, and target. Without a target, confirm the single active item or ask the user to choose.
## Preconditions
Apply Task complexity and routing and Task readiness before delegation or mutation. Record the level, brief rationale and roles/checks in the handoff. A clear user-authorized Simple or Standard task can be implemented directly without Architect when planning is not required. If DESIGN_REQUIRED, explain why and recommend design-work; stop without changes. Confirm Git state, base and authorized scope. Resolve the implementation owner using project workflow rules and role boundaries; if unclear, ask. Require only that native writing role. Establish or reuse the task branch and workspace under Workspace selection (local checkout by default).
## Steps
Delegate the assigned implementation scope to its designated owner with the original request, ready-task handoff or approved plan, project instructions, criteria, checks, base, exact workspace path and task branch. The role's write boundaries remain unchanged. Do not invoke other writing stages implicitly; if multiple owners are needed, use separate authorized stages. Keep changes within scope; stop on new material risks or expansion. Run relevant safe checks and collect actual evidence.
## Output
Readiness/authorization basis, changed paths, base/branch/workspace mode and path, implementation summary, actual verification, deviations/blockers and next step. Mark only the requested implementation complete; not READY for delivery. No automatic review, commit, push or PR.
