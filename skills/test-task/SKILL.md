---
name: test-task
description: "Write or migrate automated tests with independent Test Writer using an authorized execution-ready task or approved test scope."
---
# Test Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit authorized task or approved plan, test scope and target repository/workspace. For an implementation task include actual production diff, original requirements and criteria. Resolve ambiguous targets before proceeding.
## Preconditions
Apply Task complexity and routing and Task readiness/authorization before delegation or mutation; record or reuse the still-valid classification and verified handoff from an earlier stage. For standalone test work, do not require Architect if the task is ready. If DESIGN_REQUIRED, stop and recommend design-work. Native Test Writer available; exact test scope authorized; reuse the same task branch and workspace or establish them under Workspace selection after authorization (local checkout by default). Inspect current conventions and baseline. No production code changes or unauthorized live-system tests.
## Steps
Delegate to Test Writer in fresh context. Give requirements, ready-task handoff or approved plan, strategy, exact workspace path and task branch. Verify that the delegated writer uses that workspace before accepting results. Test observable behaviors; cover relevant positive/negative/boundary cases and regressions. For migrations compare old and new scenarios, preserve meaningful coverage and justify changes. Run targeted tests; report discovered/executed/skipped counts and actual commands/results. If production defect or additional scope appears, stop and report it, do not change production code.
## Output
Scenario coverage, test paths, actual execution evidence, gaps and next step. No automatic fixes outside test scope or delivery actions.
