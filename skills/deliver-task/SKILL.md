---
name: deliver-task
description: "Orchestrate one approved review-sized engineering task end-to-end with native agents and explicit human checkpoints."
---
# Deliver Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task description, ID or plan path, target project and selected/approved profile. Missing or ambiguous task must be resolved with user, never choose one implicitly.
## Preconditions
Check real native agent availability for requested profile and locate sibling skill instructions in the installed skills directory. Read the relevant SKILL.md before each stage; these are guidance, not callable software functions. Use native agent delegation. Stop if required skill/agents are unavailable.
## Workflow
1. Apply design-work instructions: inspect target and Git state, invoke Planner if task not already validly planned, show criteria, scope, risks, checks and profile. For broad stories/epics, return child tasks and stop until an individual task is selected. Wait for explicit approval of the exact atomic plan; no implementation/worktree before approval.
2. For full profile, apply implement-task; then test-task. For agreed test-only profile, skip Developer and apply test-task. Use one approved isolated worktree for all mutations. If production changes arise in test-only, stop.
3. Apply review-task: independent Code Reviewer plus Test Reviewer for full; Test Reviewer for test-only, adding Code Reviewer for agreed helper scope. Both review real final changes. Parallel read-only reviews if supported; never simulate.
4. Consolidate findings; route production/test defects to appropriate owner. Maximum two correction rounds across the whole run, including resumed work. Rerun relevant tests and independent reviews after corrections. Scope expansion, conflicts, remaining blockers, or unavailable required checks stop for user decision.
5. Apply verify-task to actual final snapshot. Any new correction invalidates stale evidence; stay within correction limit. Summarize results per common contract and proposed next increment. Stop before commit/push/PR. If tests or reviewers cannot run, report BLOCKED, not READY.
## Output
Required final report per contract, actual checks, individual review findings and unresolved issues, next small deliverable. Human approval of delivery is a separate action.
