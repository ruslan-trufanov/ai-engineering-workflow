---
name: deliver-task
description: "Orchestrate one approved review-sized engineering task end-to-end with native agents and explicit human checkpoints."
---
# Deliver Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task description, ID or plan path, target project and applicable project workflow rules. Missing or ambiguous task must be resolved with user, never choose one implicitly.
## Preconditions
Check real native agent availability for the applicable stages (Architect only if planning is needed or explicitly requested) and locate sibling skill instructions in the installed skills directory. Read the relevant SKILL.md before each stage; these are guidance, not callable software functions. Use native agent delegation. Stop if required skill/agents are unavailable.
## Workflow
1. Apply Task readiness and authorization: inspect target and Git state. Reuse a matching approved plan or accept a Direct task only when all readiness conditions pass. If design is required or the user explicitly requests it, apply design-work, present criteria, scope, risks, checks and proposed role/stage mapping, and wait for explicit approval. For broad stories/epics, return child tasks and stop until an individual task is selected. No implementation or branch/worktree creation before readiness and authorization.
2. Resolve the necessary implementation and testing stages using project workflow rules and the contract's Role selection section. Apply the relevant independent skill(s) in the agreed order with their assigned roles, using the same task branch and workspace established under Workspace selection (local checkout by default). No duplicate work or unnecessary agents. If additional scope or a role change is needed, stop for approval.
3. Apply review-task with independent reviewer(s) appropriate to the actual changes and applicable project requirements. Review real final changes. Parallel read-only reviews if supported; never simulate.
4. Consolidate findings; route production/test defects to appropriate owner. Respect the agreed finite correction budget across the whole run, including resumed work. Rerun relevant tests and independent reviews after corrections. Scope expansion, conflicts, remaining blockers, or unavailable required checks stop for user decision.
5. Apply verify-task to actual final snapshot. Any new correction invalidates stale evidence; stay within correction limit. Summarize results per common contract and proposed next increment. Stop before commit/push/PR. If tests or reviewers cannot run, report BLOCKED, not READY.
## Output
Required final report per contract, actual checks, individual review findings and unresolved issues, next small deliverable. Human approval of delivery is a separate action.
