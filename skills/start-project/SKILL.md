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

Apply the Documentation contract: propose a project-specific documentation map covering applicable Requirements, Architecture, Contracts and Conformance (purpose, authoritative existing/proposed path or reference, owner/update trigger and coverage status). Reuse existing sources and naming where present; suggest README and agent entry point for a new repo, with applicable product, design, roadmap/backlog and other durable docs as justified. Identify material gaps, mark deferred or inapplicable concerns and avoid duplicating code, tests or tracker records. Do not create placeholders merely to match a template.
## Output
Proposed project brief, architecture, roadmap, first tasks and documentation map. Ask user to approve decisions and proposed documentation layout before root writes agreed docs/AGENTS.md in target. Do not implement, create repo, commit or change existing project policy without explicit approval. Then select the first task through design-work/deliver-task.
