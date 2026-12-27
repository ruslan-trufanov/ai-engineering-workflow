---
name: ship-task
description: "Compatibility entrypoint for the existing planned ship-task workflow; use deliver-task for new work."
---
# Ship Task (compatibility)
Read [workflow contract](references/workflow-contract.md) and the sibling `../deliver-task/SKILL.md`.
Follow deliver-task, requiring the Planned authorization path (reuse an exact already approved plan or explicitly obtain Architect output and approval, never Direct). Select applicable roles using project rules and the shared contract; preserve isolation, independent reviews, bounded corrections and final human review.
If the sibling skill or required agents are unavailable, stop and instruct the user to reinstall the complete workflow. No automatic commit/push/PR/deploy.
