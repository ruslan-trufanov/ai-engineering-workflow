---
name: ship-task
description: "Compatibility entrypoint for the existing full gated ship-task workflow; use deliver-task for new work."
---
# Ship Task (compatibility)
Read [workflow contract](references/workflow-contract.md) and the sibling `../deliver-task/SKILL.md`.
Preserve the original explicit full-profile plan approval, isolated worktree, five real agents, independent reviews, maximum two correction rounds and final human review. Follow deliver-task in full profile only, requiring the Planned authorization path (reuse an exact already approved plan or explicitly obtain Planner output and approval, never Direct); any change of profile requires the user to explicitly choose deliver-task instead.
If the sibling skill or required agents are unavailable, stop and instruct the user to reinstall the complete workflow. No automatic commit/push/PR/deploy.
