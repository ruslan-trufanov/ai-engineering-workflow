---
name: test-task
description: "Write or migrate automated tests with independent Test Engineer using an approved task or test-only plan."
---
# Test Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit approved task or test-only plan, test scope and target worktree. For an implementation task include actual production diff, original requirements and criteria. Resolve ambiguous targets before proceeding.
## Preconditions
Native Test Engineer available. Exact test scope approved; reuse approved worktree or establish it after approval for test-only work. Inspect current conventions and baseline. No production code changes or unauthorized live-system tests.
## Steps
Delegate to Test Engineer in fresh context. Give requirements, plan and strategy. Test observable behaviors; cover relevant positive/negative/boundary cases and regressions. For migrations compare old and new scenarios, preserve meaningful coverage and justify changes. Run targeted tests; report discovered/executed/skipped counts and actual commands/results. If production defect or additional scope appears, stop and report it, do not change production code.
## Output
Scenario coverage, test paths, actual execution evidence, gaps and next step. No automatic fixes outside test scope or delivery actions.
