---
name: design-work
description: "Design and plan a feature, story, task or bug fix, evaluate solution options and decompose larger work. Does not implement."
---
# Design Work
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit user request, work item ID or plan path. Resolve ambiguity before acting. Read target project context and actual Git state.
## Preconditions
Native Architect is available, original request and target identified. For an atomic task, the root records the preliminary complexity level and rationale before delegation; for wider requests, classify selected deliverable tasks before execution. For bugs reproduce or inspect existing evidence; do not run destructive/live tests.
## Steps
Delegate to Architect in read-only context. Ask for scope classification and evidence that may warrant revising the task complexity, appropriate architectural/solution options and tradeoffs, minimal delivery strategy and applicable role responsibilities, dependencies, criteria, affected paths, risks, unknowns and checks. If larger than an atomic outcome, return ordered child tasks with measurable criteria and dependency order; do not write code. Use estimates as ranges with assumptions; suggest discovery spikes for major unknowns. Apply the Documentation contract: identify affected existing sources across the relevant Requirements, Architecture, Contracts and Conformance concerns; propose a durable module specification or ADR only when warranted, separate from the task plan. When explicitly asked to assess documentation for an existing project, map its current sources to the four concerns and propose only material gaps; do not restart start-project or require a new directory layout. Specify proposed paths and ownership without writing files.
## Output
Proposed plan/roadmap, updated task complexity/rationale where applicable, applicable role/stage mapping, acceptance criteria, out-of-scope work, baseline/checks, documentation impact (or no impact), and review-sized increments. Present to user for approval; only root may save approved work item or other authorized documentation artifacts. Stop; separate implementation is explicitly requested. No branch/worktree before plan approval.
