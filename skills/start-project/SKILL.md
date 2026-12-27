---
name: start-project
description: "Plan a new project from a product brief: architecture, risks, roadmap and small deliverable tasks. No application implementation."
---
# Start Project
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit project name/root and product brief, desired outcomes and constraints. If unclear, discuss assumptions and ask only necessary questions. Inspect the target if it exists.
## Preconditions
Native Architect available. New project or explicitly requested planning for existing one; preserve current files. Planning only, no code scaffolding or Git mutations.
## Steps
Delegate read-only project planning. Produce product goals/non-goals, architecture options and rationale, risk register, security/privacy/cost constraints, testing and release approach, assumptions, discovery spikes, suggested project conventions and quality gates. Decompose roadmap into epics/stories/tasks or the project's chosen hierarchy. Each first wave task has ID, outcome, dependencies, criteria, suggested affected areas, test strategy; broad later items can remain provisional. Prefer small reviewable delivery increments, not arbitrary limits on planning. Include next recommended task and why.
## Output
Proposed project brief, architecture, roadmap, and first tasks. Ask user to approve decisions before root writes agreed docs/AGENTS.md in target. Do not implement, create repo, commit or change existing project policy without explicit approval. Then select the first task through design-work/deliver-task.
