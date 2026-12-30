---
name: deliver-task
description: "Orchestrate one approved review-sized engineering task end-to-end with native agents and explicit human checkpoints."
---
# Deliver Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task description, ID or plan path, target project and applicable project workflow rules. Missing or ambiguous task must be resolved with user, never choose one implicitly.
## Preconditions
Apply the shared Follow-up handling policy first when continuing an existing task. A previous delivery invocation alone does not authorize another run. If the follow-up is answer-only, answer and stop before the workflow; if scope or the intended skill is ambiguous, ask and wait before delegation. Resume only unfinished or affected stages and retain the required independent review and verification gates.
Check real native agent availability for the applicable stages (Architect only if planning is needed or explicitly requested) and locate sibling skill instructions in the installed skills directory. Read the relevant SKILL.md before each stage; these are guidance, not callable software functions. Use native agent delegation. Stop if required skill/agents are unavailable.
## Workflow
1. Apply Task readiness and authorization: inspect target and Git state. Reuse a matching approved plan or accept a Direct task only when all readiness conditions pass. If design is required or the user explicitly requests it, apply design-work, present criteria, scope, risks, checks and proposed role/stage mapping, and wait for explicit approval. For broad stories/epics, return child tasks and stop until an individual task is selected. No implementation or branch/worktree creation before readiness and authorization.
2. Resolve the necessary implementation and testing stages using project workflow rules and the contract's Role selection section. Apply the relevant independent skill(s) in the agreed order with their assigned roles, using the same task branch and workspace established under Workspace selection (local checkout by default). No duplicate work or unnecessary agents. Apply the Documentation contract within the approved scope: root records documentation impact and ensures applicable durable docs and work item are current before independent review. If additional scope or a role change is needed, stop for approval.
3. Apply review-task with independent reviewer(s) appropriate to the actual changes and applicable project requirements. Review real final changes, including affected documentation. Parallel read-only reviews if supported; never simulate.
4. Consolidate findings; route production/test defects to appropriate owner. Respect the agreed finite correction budget across the whole run, including resumed work. Rerun relevant tests and independent reviews after corrections. Scope expansion, conflicts, remaining blockers, or unavailable required checks stop for user decision.
5. Apply verify-task to actual final snapshot. Any new correction invalidates stale evidence; stay within correction limit. Summarize results per common contract and proposed next increment. Stop before commit/push/PR. If tests or reviewers cannot run, report BLOCKED, not READY.
## Execution trace
Keep a compact trace from actual native delegation results as stages run. For every exit (READY FOR USER REVIEW, CHANGES REQUIRED, BLOCKED, or waiting for approval), include the trace in the report, including when no agents were launched.

- List each actual native subagent invocation in execution order: stage, configured role, host-provided agent/thread ID when exposed, latest observed status (RUNNING, COMPLETED, FAILED, CANCELLED, or UNKNOWN), and a one-line outcome or blocker. Distinguish completed agent execution from successful quality gates.
- Include the **actual** model and reasoning level only when identified in reliable host execution metadata for that invocation. If the host does not report either, write `UNKNOWN` for that field. If a host explicitly confirms that reasoning does not apply, write `N/A`. Requested, inherited or configured values are not evidence of effective runtime settings; distinguish any requested values separately if relevant. Do not infer cost or token use from these fields.
- Record repeat invocations or corrections as separate executions; do not claim a new agent for follow-up messages to an existing one. For resumed tasks, use only verified prior execution evidence and mark it as prior.
- Derive the trace from observed delegation calls and their results, not from the proposed plan or a role name in text. If the host does not expose an identifier, state `not exposed`; if launch or completion cannot be verified, state that uncertainty. A failed launch is not a launched agent; report required unavailable roles as BLOCKED. Never fabricate an identifier, status, result, or independent review.
- List any omitted stages with a short reason (not applicable, pending, or blocked); indicate planning or verification performed by the root as root work, not as a native subagent. Keep role selection project-defined.
- Use one concise row per execution (Stage | Role | Agent ID | Model | Reasoning | Status | Outcome). Reuse existing evidence; do not spawn extra agents, repeat work, or perform additional tool calls solely to generate the trace.

## Output
Required final report per contract, execution trace, actual checks, documentation updates or reason not applicable, individual review findings and unresolved issues, next small deliverable. Human approval of delivery is a separate action.
