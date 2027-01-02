---
name: review-task
description: "Independently review a specified task, diff, branch or pull request with Code Reviewer and/or Test Reviewer."
---
# Review Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task ID, approved plan, diff, branch/ref or accessible PR. Confirm exact comparison base and target; for standalone review no plan is required, but report unknown requirements.
## Preconditions
Relevant native read-only reviewers available; actual scoped changes accessible, including new/untracked files for local diff. For a standalone task review, classify complexity using available evidence before delegation (provisional if requirements are unknown); otherwise reuse/reassess the handoff's level. Resolve reviewer responsibilities from explicit review scope, project workflow rules and role boundaries; ask if unclear.
## Steps
Delegate independently with fresh contexts. Supply original requirements when available, ready-task handoff or plan, criteria, instructions, actual diff and test evidence. Review correctness, scope, architecture, security, regression, coverage and flaky/ineffective assertions as relevant. Each finding needs severity, location, impact and concrete correction. Inspect real changes, not summaries. If actual changes introduce additional review responsibilities, report them before declaring review complete.
## Output
Separate code/test review findings and acceptance/coverage assessment, reviewed snapshot, missing evidence and residual risk. BLOCKER/HIGH block readiness; unresolved MEDIUM requires user decision. Do not modify files or claim verification passed. Standalone review reports findings only.
