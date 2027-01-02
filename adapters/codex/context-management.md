## Codex delegation adapter

This appendix maps the shared Context management and delegation policy to Codex. It is instruction-level guidance, not a runtime setting.

- For each new subagent, explicitly set `fork_turns="none"` in the native spawn invocation when the current tool schema exposes that parameter. Pass the compact, self-contained handoff as the task message and select the named role. Do not omit the parameter or use full conversation inheritance solely for convenience.
- If the current Codex version exposes an equivalent fresh-context mechanism instead, use that mechanism. Do not invent unsupported parameters or add `fork_turns` to generated agent TOML or skill UI metadata. If there is no verified isolated launch mechanism, follow the shared contract's limitation/approval rule, including BLOCKED for required independent review.
- For corrections within the same authorized task, message/resume the existing writing agent when supported and appropriate; distinguish that from spawning a new one. Use a fresh isolated agent for independent reviews. Record the observed context mode (or unknown) in existing delivery evidence without additional calls just to collect usage.

### Codex token usage evidence

Use actual native invocation/turn usage metadata when exposed to the orchestrator. The documented non-interactive `codex exec --json` stream emits a `turn.completed` usage object (see [Codex non-interactive mode](https://learn.chatgpt.com/docs/non-interactive-mode)); this evidence is usable for an already-observed execution, not a guarantee of per-subagent attribution in every host. Do not rerun a skill through CLI just to obtain usage or substitute session-wide/account-wide limits for task-level counts. If the host only exposes an aggregate or lacks usage metadata, report it as unattributed or UNKNOWN under the shared Token usage reporting policy. Do not access restricted session files, raw transcripts or credentials.
