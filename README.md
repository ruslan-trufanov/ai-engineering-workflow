# ai-engineering-workflow

Single source of truth for reusable AI engineering agents and a gated `ship-task` workflow, with thin native adapters for **Cursor** and **OpenAI Codex**.

Shared role definitions and workflow instructions stay tool-independent. Project-specific rules stay in each target repository's `AGENTS.md` and docs.

## Architecture

```text
agents/           Universal role definitions (plain Markdown)
skills/ship-task/ Shared workflow (Agent Skills format)
adapters/cursor/  Cursor frontmatter + install paths
adapters/codex/   Codex TOML agents + install paths
install.sh        Install selected adapter(s) into a target Git repo
```

Adapters generate native config from the shared Markdown. They do not keep separate copies of agent or workflow logic.

## Agents

| Agent | Role | Writes |
| --- | --- | --- |
| `planner` | Read-only architect: plan, acceptance criteria, testing strategy | No |
| `developer` | Production implementation in an isolated branch/worktree | Yes (production) |
| `test-engineer` | Automated tests against acceptance criteria | Yes (tests only) |
| `code-reviewer` | Independent review of the real implementation diff | No |
| `test-reviewer` | Independent review of test quality and evidence | No |

All agents must respect project instructions, stay in scope, report blockers honestly, and never fabricate results.

## ship-task workflow

The root agent is the orchestrator. It delegates to the five agents, waits for your approval after planning, and stops before commit/push/PR.

```mermaid
flowchart TD
  start[User request] --> prep[Read AGENTS.md and Git state]
  prep --> plan[Planner]
  plan --> approve{User approves plan?}
  approve -->|changes requested| plan
  approve -->|approved| worktree[Create branch and worktree]
  worktree --> dev[Developer]
  dev --> test[Test Engineer]
  test --> reviews[Code Reviewer and Test Reviewer]
  reviews --> findings{Blocking findings?}
  findings -->|yes and under limit| correct[Developer / Test Engineer fixes]
  correct --> reviews
  findings -->|no or limit reached| report[Final report]
  report --> stop[Stop for user review]
```

Phases: Planning → approval gate → Implementation → Testing → Independent review → Corrections (max two rounds) → Final report (`READY FOR USER REVIEW` | `CHANGES REQUIRED` | `BLOCKED`).

## Install into a project

From the **root of a target Git repository** (not this repo):

```bash
# Cursor only
/path/to/ai-engineering-workflow/install.sh cursor

# Codex only
/path/to/ai-engineering-workflow/install.sh codex

# Both
/path/to/ai-engineering-workflow/install.sh all
```

The installer:

- Resolves its own source directory
- Uses the current working directory as the target
- Requires a Git repository root
- Refuses to install into this source repository
- Creates missing directories
- Skips identical files
- Asks before overwriting different files
- Never modifies `AGENTS.md`, `.gitignore`, app source, unrelated agents/skills, unrelated tool config, or Git config

### Update an existing install

Re-run the same command. Identical files are skipped; divergent files prompt before overwrite.

### Keep installed files local (optional)

If you do not want adapter output in version control, add paths to the target repo's local exclude file (not `.gitignore`):

```bash
cat >> .git/info/exclude <<'EOF'
.cursor/agents/
.cursor/skills/ship-task/
.codex/agents/
.agents/skills/ship-task/
EOF
```

## Invoke ship-task

### Cursor

1. Install the Cursor adapter into the project.
2. In Agent chat, run `/ship-task` (or type `/` and select `ship-task`).
3. Provide the task. The orchestrator should delegate to the installed subagents.

Manual subagent example:

```text
Use the planner subagent to produce an implementation plan for: <request>
```

### Codex

1. Install the Codex adapter into the project.
2. In Codex CLI or IDE, invoke the skill with `$ship-task` (or `/skills` and select it).
3. Provide the task. Ask Codex to spawn the named custom agents (`planner`, `developer`, `test-engineer`, `code-reviewer`, `test-reviewer`).

Example:

```text
$ship-task
Ship this task using the installed custom agents. Delegate to planner first and wait for my approval before implementation.
```

## Permissions: native vs instruction-based

| Tool | Read-only enforcement |
| --- | --- |
| **Cursor** | Native: `readonly: true` on `planner`, `code-reviewer`, and `test-reviewer`. `developer` and `test-engineer` use `readonly: false`. |
| **Codex** | Custom agent files **cannot** override `sandbox_mode` or approval policy. Subagents inherit the parent session sandbox. Read-only roles are enforced by agent instructions only. Set a suitable parent sandbox before delegating. |

Neither adapter hardcodes model IDs. Agents inherit the parent/default model.

## Configure models later (optional)

### Cursor

Edit the generated file under `.cursor/agents/<name>.md` and set `model` to a supported ID, or leave `inherit`.

### Codex

Edit `.codex/agents/<name>.toml` and optionally set `model` / `model_reasoning_effort`. Omitting them keeps parent inheritance.

Prefer editing shared `agents/*.md` and re-running the installer when you want portable instruction changes. Keep model IDs only in the generated native files (or re-apply after install).

## Project `AGENTS.md` vs shared workflow

| Layer | Owns |
| --- | --- |
| This repository | Universal roles + `ship-task` orchestration |
| Target `AGENTS.md` / project docs | App architecture, commands, conventions, constraints, role extensions |

All agents read and respect project instructions. **Project-Specific Extensions** (role extras under Agent Extensions) are wired only into the writing agents: `developer` and `test-engineer`. Do not put application-specific logic in this repository.

### Extend a writing role in one project only

In that project's `AGENTS.md`:

```markdown
## Agent Extensions

### developer

- Also own migrations and feature flags for this change.
- Update public API docs when endpoints change.
- Run `npm run typecheck` before reporting verification.

### test-engineer

- Prefer the existing Playwright suite for UI flows.
```

Use the agent name as the subsection (`developer`, `test-engineer`). These are additive requirements for those roles only. If they conflict with the shared role or the approved plan, the agent must report the conflict instead of silently ignoring it.

After updating shared agent definitions, re-run `install.sh` in each project so generated native agent files pick up the change.

## Add another adapter

1. Create `adapters/<tool>/install.sh` that reads `agents/*.md` and `skills/ship-task/SKILL.md`.
2. Emit only that tool's documented native format and install paths.
3. Wire the tool name in the root `install.sh` command list.
4. Document invocation syntax and permission limitations in this README.
5. Verify with a disposable Git repo.

## Known differences and limitations

- **Delegation:** Both tools support native subagent delegation. If delegation is unavailable in a given environment, `ship-task` must stop rather than simulate it.
- **Cursor permissions:** `readonly` is a real runtime restriction for file edits and state-changing shell commands.
- **Codex permissions:** Per-agent sandbox overrides are not supported; use parent session permissions plus instructions.
- **Skill paths:** Cursor install uses `.cursor/skills/ship-task`. Codex install uses `.agents/skills/ship-task` (plus optional `agents/openai.yaml` metadata).
- **Agent formats:** Cursor uses Markdown + YAML frontmatter; Codex uses TOML with `developer_instructions`.
- **No runtime claimed here:** This repo ships files and an installer only. Cursor/Codex runtime behavior depends on your installed client versions.

## Verification note

Installer behavior can be checked with temporary Git repositories. Runtime subagent/skill behavior inside Cursor or Codex is not verified by this repository's files alone.
