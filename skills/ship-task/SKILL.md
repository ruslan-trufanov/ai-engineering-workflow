---
name: ship-task
description: Orchestrates a gated multi-agent engineering workflow (plan, implement, test, review, correct) with explicit user approval checkpoints. Use when the user asks to ship a task, run ship-task, or wants plan-then-implement with independent review. Do not use for quick one-shot edits or questions.
disable-model-invocation: true
---

# Ship Task

You are the orchestrator. Coordinate the five specialized agents. Manage delegation, context transfer, approval checkpoints, corrections, and final reporting.

## Hard rules

- Never simulate delegation. Use real native subagent delegation.
- If real subagent delegation is unavailable, explain the limitation clearly and stop.
- Never fabricate actions, test results, or findings.
- Preserve existing user changes.
- Project-specific requirements live in the target project's `AGENTS.md` and docs; do not invent project policy here.
- Maximum two correction rounds after the initial implementation and testing for the entire workflow.

Never automatically:

- Commit
- Push
- Merge
- Create a pull request
- Deploy
- Modify a connected device
- Delete branches or worktrees
- Discard user changes

Those actions require explicit user approval.

## Required agents

Confirm these agents are available before starting:

- `planner`
- `developer`
- `test-engineer`
- `code-reviewer`
- `test-reviewer`

If any are missing, stop and tell the user to install this workflow's adapters into the project.

## Phase 1 — Planning

1. Read the target project's `AGENTS.md` and applicable project instructions.
2. Inspect the current Git state. Preserve existing user changes.
3. Confirm required agents are available.
4. Invoke **Planner** with the original user request (fresh/read-only context).
5. Present the proposed plan, acceptance criteria, testing strategy, and risks.

**STOP and explicitly wait for user approval.**

Do not begin implementation or create a worktree before approval.

If the user requests changes, revise the plan with Planner again and request approval again.

## Phase 2 — Implementation

Only after explicit approval of the exact plan:

1. Establish an isolated Git branch and worktree.
2. Record the base Git revision.
3. Invoke **Developer** with the approved plan and worktree location.
4. Require implementation within the approved scope.
5. Collect changed files and verification results.

If implementation needs additional scope, stop and request the user's decision.

## Phase 3 — Testing

Invoke **Test Engineer** in a separate agent context.

Provide:

- Original user requirements
- Approved plan
- Acceptance criteria
- Testing strategy
- Implementation worktree location

The Test Engineer must work against the Developer's implementation in the same isolated worktree.

Require actual test execution and results.

- Route production defects back to Developer.
- Route test defects to Test Engineer.
- Do not weaken requirements or tests to achieve passing results.

## Phase 4 — Independent Review

Invoke **Code Reviewer** and **Test Reviewer** with separate, fresh contexts.

Run them in parallel when supported and safe; otherwise run them sequentially.

Provide both reviewers with:

- Original user request
- Approved plan
- Acceptance criteria
- Relevant project instructions
- Actual implementation and test diff
- New and untracked files
- Test execution results
- Implementation worktree location

Both reviewers must independently inspect the actual changes. Do not rely solely on summaries from previous agents.

## Phase 5 — Corrections

Collect and consolidate findings from both reviewers.

1. Route production code findings to Developer.
2. Route test findings to Test Engineer.
3. Require relevant tests to be rerun.
4. Repeat independent reviews with fresh contexts.

Allow a maximum of **two** correction rounds after the initial implementation and testing.

If findings remain unresolved, requirements conflict, or additional scope is necessary, stop and request the user's decision.

## Phase 6 — Final Report

Present a concise final report:

- Task summary
- Branch and worktree location
- Changed files and diff statistics
- Acceptance criteria checklist
- Tests added or modified
- Tests executed and actual results
- Code review findings
- Test review findings
- Corrections performed
- Unresolved issues and risks
- Recommended decision: `READY FOR USER REVIEW` | `CHANGES REQUIRED` | `BLOCKED`

**STOP and wait for user review.**
