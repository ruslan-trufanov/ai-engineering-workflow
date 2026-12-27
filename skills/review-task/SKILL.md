---
name: review-task
description: "Independently review a specified task, diff, branch or pull request with Code Reviewer and/or Test Reviewer."
---
# Review Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task ID, approved plan, diff, branch/ref or accessible PR. Confirm exact comparison base and target; for standalone review no plan is required, but report unknown requirements.
## Preconditions
Relevant native read-only reviewers available; actual scoped changes accessible, including new/untracked files for local diff. Confirm requested review mode: both by default for full delivery, test review for test-only, code review for code-only inspection.
## Steps
Delegate independently with fresh contexts. Supply original requirements when available, ready-task handoff or plan, criteria, instructions, actual diff and test evidence. Review correctness, scope, architecture, security, regression, coverage and flaky/ineffective assertions as relevant. Each finding needs severity, location, impact and concrete correction. Inspect real changes, not summaries. For test-only shared helpers, recommend code reviewer if architectural risk exists.
## Output
Separate code/test review findings and acceptance/coverage assessment, reviewed snapshot, missing evidence and residual risk. BLOCKER/HIGH block readiness; unresolved MEDIUM requires user decision. Do not modify files or claim verification passed. Standalone review reports findings only.
