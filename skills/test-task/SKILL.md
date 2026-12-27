---
name: test-task
description: "Write or migrate automated tests with independent Test Engineer using an authorized execution-ready task or test-only plan."
---
# Test Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit authorized task or test-only plan, test scope and target repository/worktree. For an implementation task include actual production diff, original requirements and criteria. Resolve ambiguous targets before proceeding.
## Preconditions
Apply Task readiness and authorization before mutation; reuse the verified handoff from an earlier stage when still valid. For standalone test-only work, do not require Planner if the task is ready. If DESIGN_REQUIRED, stop and recommend design-work. Native Test Engineer available; exact test scope authorized; reuse approved worktree or establish it after authorization. Inspect current conventions and baseline. No production code changes or unauthorized live-system tests.
## Steps
Delegate to Test Engineer in fresh context. Give requirements, ready-task handoff or approved plan, and strategy. Test observable behaviors; cover relevant positive/negative/boundary cases and regressions. For migrations compare old and new scenarios, preserve meaningful coverage and justify changes. Run targeted tests; report discovered/executed/skipped counts and actual commands/results. If production defect or additional scope appears, stop and report it, do not change production code.
## Output
Scenario coverage, test paths, actual execution evidence, gaps and next step. No automatic fixes outside test scope or delivery actions.
