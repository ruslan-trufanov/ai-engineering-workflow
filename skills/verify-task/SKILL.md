---
name: verify-task
description: "Execute actual project-defined quality gates for a specified task or diff; report objective evidence without changing source."
---
# Verify Task
Read [workflow contract](references/workflow-contract.md).
## Input
Explicit task, plan/diff or target ref/worktree and approved verification scope. Confirm target if absent or ambiguous.
## Preconditions
Git state and required checks are known from the ready-task handoff or agreed plan/project instructions/CI. Identify safe test environment. Gate requirements and exceptions must be explicit; do not treat missing commands as passing. No new required agent; root runs tool-backed checks.
## Steps
Run authorized project checks (e.g. targeted tests, lint, typecheck, build as applicable), preserving actual exit codes and execution output. Check scope and criteria evidence, required independent reviews and known baseline problems. Distinguish FAIL, NOT RUN and NOT APPLICABLE; empty or skipped required tests do not pass. Capture the final change snapshot and reject stale evidence. If any required check cannot run, explain why; do not modify source or silently omit it.
## Output
Gate table (name, command, scope, result, evidence/limitation), base/target snapshot, unresolved criteria and READY/CHANGES REQUIRED/BLOCKED recommendation for the verified task. Only READY when all required gates and reviews passed or explicit approved exceptions are documented. No commit, push, PR, or automatic corrections.
