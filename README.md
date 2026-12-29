# ai-engineering-workflow

Single source of truth for reusable AI engineering agents and composable, gated engineering skills, with thin native adapters for **Cursor**, **OpenAI Codex**, and **GitHub Copilot**.

Shared role definitions and workflow instructions stay tool-independent. Project-specific rules stay in each target repository's `AGENTS.md` and docs.

## Architecture

```text
agents/            Universal role definitions and shared discovery descriptions
skills/            Shared skills (Agent Skills format)
skills/_shared/    Canonical workflow contract
adapters/cursor/   Cursor frontmatter + install paths
adapters/codex/    Codex TOML agents + invocation guidance + install paths
adapters/copilot/  GitHub Copilot agent profiles + install paths
install.sh         Install selected adapter(s) into a target Git repo
```

Adapters generate native config from shared Markdown and `agents/descriptions.tsv` and add explicit invocation metadata (Cursor/Copilot frontmatter, Codex openai.yaml). They do not keep separate copies of agent or workflow logic. Only installation paths, native formats, permissions and host-specific invocation guidance/metadata belong to adapters.

## Agents

| Agent | Role | Writes |
| --- | --- | --- |
| `architect` | Read-only architect: plan, acceptance criteria, testing strategy | No |
| `developer` | Production implementation on the task branch | Yes (production) |
| `test-writer` | Writes, maintains and runs automated tests against acceptance criteria | Yes (tests only) |
| `code-reviewer` | Independent review of the real implementation diff | No |
| `test-reviewer` | Independent review of test quality and evidence | No |

All agents must respect project instructions, stay in scope, report blockers honestly, and never fabricate results.

## Skills and workflow

The native host/root agent orchestrates native subagents. Skills are independently invocable instructions with explicit input, preconditions and output contracts; they are not executable function calls. All use the [canonical shared contract](skills/_shared/workflow-contract.md).

| Skill | Input | Result |
| --- | --- | --- |
| `start-project` | Project root/name and product brief | Architecture, risk register, roadmap and small proposed tasks; no app implementation |
| `design-work` | Request, task ID or plan | Plan or decomposition with acceptance criteria and risks; human approval |
| `implement-task` | Authorized execution-ready task | Scoped implementation by designated writing role in the selected task workspace; DESIGN_REQUIRED if not ready |
| `test-task` | Authorized ready task or approved plan | Independent tests and actual execution evidence |
| `review-task` | Task, diff, branch or PR | Independent review findings |
| `review-feedback` | Existing review reference or supplied feedback, with target changes | Numbered evidence-backed triage, proposed fixes and draft replies; stops for selection |
| `verify-task` | Explicit task/diff and verification scope | Objective project-defined quality gate evidence |
| `deliver-task` | Explicit task/plan and project workflow rules | End-to-end delivery report, stops before commit/push/PR |
| `work-status` | Project or task | Read-only status and next step |

A missing target or ambiguous active task requires confirmation; a writing skill requires an authorized execution-ready task and review-sized scope, not necessarily a formal plan. Use project-specific review-size guidance; file count is not a complexity metric. Large requests require design/decomposition before implementation; each delivery includes a clear next increment. The orchestrator keeps the authorized work item and evidence in the target project's existing plan system or agreed Markdown files (e.g. `.engineering/work/<id>.md`). These are checkpoint artifacts, not a new task-tracking runtime or authorization.

### Review feedback

Use `review-feedback <review reference>` (or provide comments as text and identify the change set). The project defines the authorized source and how the host reads it. Existing reviewers assess the supplied feedback against the actual changes, deduplicate by root cause, distinguish already addressed or invalid comments, and propose numbered fixes, replies and review-sized batches. For example, select items 2 and 4 and explicitly request `deliver-task` for the approved batch. No automatic implementation, external replies or thread resolution. A new independent review and verification are still required for end-to-end delivery of the resulting fix.

### Task readiness

- **Direct:** Pass a clear task description or an accessible task ID to `implement-task`, `test-task`, or `deliver-task`. The root checks the exact target, scope, criteria, existing patterns, dependencies, role ownership, risks and verification path. A direct user execution request authorizes only that bounded scope. No separate Architect or duplicate approval is required when the task is ready.
- **Planned:** Use `design-work` for unresolved design or risks, broader work, or when you want architectural options. Approve the resulting task/plan before mutation. An exact previously approved plan can be reused.
- **Unsure?** Invoke `implement-task`. If the readiness gate fails because design is needed, it returns DESIGN_REQUIRED with reasons and recommends `design-work`; it does not silently start Architect. Missing input instead prompts for clarification. In end-to-end `deliver-task`, planning when required is part of the requested workflow, but approval remains mandatory.

Role selection is project-defined. The core has no named delivery profiles or mandatory fixed agent sequence. A project may configure stages and roles in AGENTS.md. Without such rules, the orchestrator selects the necessary work from the explicit scope and role boundaries, and asks when unclear. Independent review and objective verification remain necessary for delivery. A bug fix includes diagnosis/reproduction and regression verification. Unknown material risks require design.

Examples: an explicit request to remove an unused function after checking references, or migrate a test to an existing pattern while preserving coverage, may be Direct. A flaky test with unknown cause or a new subsystem needs investigation/design. A tracker ticket alone is not user authorization; the user must request execution.

Every delivery preserves the same task branch and workspace, a finite correction budget (default two rounds, configurable per project), actual final diff verification, required quality gates and final human approval. Standalone review/verify do not mutate source. Required unavailable checks or agents are blockers, not simulated successes.

### Context management

New subagents start with fresh conversation context by default. The root passes a compact task handoff, exact scope and useful references instead of the whole chat. This is separate from worktree isolation: the agents still share the task workspace and branch. A clear Direct task does not need planning or prior chat history. Reuse a writing agent for corrections to the same task while its context remains useful; independent reviews start fresh. Start fresh conversations for distinct tasks with the saved handoff.

The Codex installer appends its [native delegation guidance](adapters/codex/context-management.md) to each installed contract, using `fork_turns="none"` when the spawn tool exposes it. This is an instruction for the invoking agent, not an agent TOML configuration or enforced runtime feature. Other hosts receive only the provider-neutral contract. If a host cannot provide fresh context, the root reports that limitation rather than silently copying the full history. Required independent review remains mandatory.

### Documentation contract

The shared contract defines responsibilities and discovery, not a mandatory folder layout. `start-project` proposes a documentation map; `design-work` identifies documentation impact and distinguishes a durable module specification or decision from a task plan; `deliver-task` keeps affected documentation and evidence consistent with implementation. Respect existing repositories and trackers.

An illustrative layout for a new product (not a scaffold or required files):

```text
README.md                   # overview, status and verified getting-started commands
AGENTS.md                   # short project rules and links
docs/
  product.md                # goals, users, requirements, non-goals
  architecture.md           # system boundaries, dependencies, data flows
  design.md                 # interactions and UI, if applicable
  testing.md                # risks, strategy, objective checks
  roadmap.md                # outcomes and milestones
  backlog.md                # task IDs, dependencies, acceptance criteria
  adr/                      # significant decisions; one record per decision
  modules/                  # durable specifications only when needed
  security.md               # optional risk-specific guidance
.engineering/work/<id>.md   # authorized task plan, progress, evidence
```

Adapt, combine, omit or rename these artifacts to suit the project. A test repository may need only its README, agent instructions, test conventions and existing tracker. A module specification can include purpose, public interfaces, dependencies, invariants, error handling and verification. An ADR records context, alternatives, decision, consequences and status. Keep long-lived specifications separate from task handoffs; no empty documents just to satisfy a convention. No installer changes are required: each skill receives the same canonical documentation contract.

### Workspace selection

For a single task, the default is a dedicated Git branch in the current local checkout, so changes are immediately visible in your IDE. The orchestrator checks Git state and creates the branch only after task readiness and authorization. It reuses the matching task branch and workspace for implementation, tests, review and verification. Unrelated or ambiguous changes are a blocker, not a reason to automatically stash or switch to another workspace.

Use a separate worktree for each parallel task, or when you explicitly request isolation. Multiple roles in one sequential delivery do not require multiple worktrees. In a host with Local/Worktree modes, select Local for the default behavior; the workflow cannot silently move an existing host-managed worktree to your local checkout. Commit, push and PR creation still require explicit approval.

Example in Codex: `$start-project <project>` (provide brief), then `$deliver-task TASK-001` with its approved plan. In Cursor choose `/deliver-task` and provide the desired task. Copilot: ask to use the installed named skill.

## Install into a project

From the **root of a target Git repository** (not this repo):

```bash
# Cursor only
/path/to/ai-engineering-workflow/install.sh cursor

# Codex only
/path/to/ai-engineering-workflow/install.sh codex

# GitHub Copilot only
/path/to/ai-engineering-workflow/install.sh copilot

# All adapters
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

Re-run the same command. Identical files are skipped; divergent files prompt before overwrite. Accept or review all managed skill/contract updates together: declining individual files may leave an older, mixed installation. Unrelated files are preserved.

### Migrate renamed agents

`planner` is now `architect`; `test-engineer` is now `test-writer`. Skill names have not changed. Upgrading installs the new names and warns about old files without deleting them. Review and migrate any custom model settings or overrides from the old files, update project `Agent Extensions` headings and workflow rules to the new names, and manually remove obsolete agent files once safe. Reload your agent host after the migration. Fresh installations contain only the five current role names.

### Keep installed files local (optional)

If you do not want adapter output in version control, add paths to the target repo's local exclude file (not `.gitignore`):

```bash
cat >> .git/info/exclude <<'EOF'
.cursor/agents/
.cursor/skills/
.codex/agents/
.agents/skills/
.github/agents/
.github/skills/
EOF
```

## Invoke skills

### Cursor

1. Install the Cursor adapter into the project.
2. In Agent chat, run `/deliver-task` (or type `/` and select `deliver-task`).
3. Provide the task. The orchestrator should delegate to the installed subagents.

Manual subagent example:

```text
Use the architect subagent to produce an implementation plan for: <request>
```

### Codex

1. Install the Codex adapter into the project.
2. In Codex CLI or IDE, invoke the skill with `$deliver-task` (or `/skills` and select it).
3. Provide the task. Use the applicable named custom agents according to project rules, task scope and role responsibilities.

Example:

```text
$deliver-task
Ship this task using the installed custom agents. Delegate to architect first and wait for my approval before implementation.
```

### GitHub Copilot

1. Install the Copilot adapter into the project (and commit/merge the generated `.github/` files if you use Copilot cloud agent).
2. Start from the skill or ask Copilot to follow `deliver-task`.
3. Select or name the custom agents as needed.

Examples:

```text
Follow the deliver-task skill. Use the architect custom agent first and wait for my approval before implementation.
```

```text
Use the architect subagent to produce an implementation plan for: <request>
```

In Copilot CLI, custom agents can also be chosen with `/agent` (see current Copilot CLI docs).

## Permissions: native vs instruction-based

| Tool | Read-only enforcement |
| --- | --- |
| **Cursor** | Native: `readonly: true` on `architect`, `code-reviewer`, and `test-reviewer`. `developer` and `test-writer` use `readonly: false`. |
| **Codex** | Custom agent files **cannot** override `sandbox_mode` or approval policy. Subagents inherit the parent session sandbox. Read-only roles are enforced by agent instructions only. Set a suitable parent sandbox before delegating. |
| **Copilot** | Native-ish via `tools`: read-only roles get `read`, `search`, and `execute` (no `edit`). Writing roles omit `tools` (all tools). `execute` can still mutate via shell, so instructions remain required for true read-only behavior. |

Neither adapter hardcodes model IDs. Agents inherit the parent/default model.

## Configure models later (optional)

### Cursor

Edit the generated file under `.cursor/agents/<name>.md` and set `model` to a supported ID, or leave `inherit`.

### Codex

Edit `.codex/agents/<name>.toml` and optionally set `model` / `model_reasoning_effort`. Omitting them keeps parent inheritance.

### Copilot

Edit `.github/agents/<name>.agent.md` and optionally set `model`. Omitting it keeps the default/inherited model.

Prefer editing shared `agents/*.md` and re-running the installer when you want portable instruction changes. Keep model IDs only in the generated native files (or re-apply after install).

## Project `AGENTS.md` vs shared workflow

| Layer | Owns |
| --- | --- |
| This repository | Universal roles + composable skills + shared contract |
| Target `AGENTS.md` / project docs | App architecture, commands, conventions, constraints, role extensions |

All agents read and respect project instructions. **Project-Specific Extensions** (role extras under Agent Extensions) are supported by all five roles, within their existing write permissions. Do not put application-specific logic in this repository.

### Configure workflow in a project

The following is illustrative **target-project AGENTS.md** content, not a shared preset or reserved host setting:

```markdown
## Workflow rules

- For changes confined to automated test scenarios, use test-task with
  test-writer for implementation, review-task with test-reviewer,
  then verify-task. Do not invoke developer for this scope.
- For other changes, use the responsible roles and checks required by
  the task. Ask if ownership is unclear.
- Prefer increments of 4–5 files when practical; explain exceptions.
- Limit correction rounds to two.
```

This is a project rule, not a new skill or global task category. Do not copy these sample requirements into projects where they do not apply. Independent review, verification and approval safeguards still apply.

### Extend a role in one project only

In that project's `AGENTS.md`:

```markdown
## Agent Extensions

### developer

- Also own migrations and feature flags for this change.
- Update public API docs when endpoints change.
- Run `npm run typecheck` before reporting verification.

### test-writer

- Prefer the existing Playwright suite for UI flows.
```

Use the agent name as the subsection (`developer`, `test-writer`). These are additive requirements for those roles only. If they conflict with the shared role or the approved plan, the agent must report the conflict instead of silently ignoring it.

After updating shared agent definitions, re-run `install.sh` in each project so generated native agent files pick up the change.

## Add another adapter

1. Create `adapters/<tool>/install.sh` that reads `agents/*.md` and calls `install_shared_skills` from the common adapter library.
2. Emit only that tool's documented native format and install paths.
3. Wire the tool name in the root `install.sh` command list.
4. Document invocation syntax and permission limitations in this README.
5. Verify with a disposable Git repo.

## Known differences and limitations

- **Delegation:** Cursor, Codex, and Copilot support native subagent/custom-agent delegation in documented environments. If required delegation is unavailable, the selected skill must stop rather than simulate it.
- **Cursor permissions:** `readonly` is a real runtime restriction for file edits and state-changing shell commands.
- **Codex permissions:** Per-agent sandbox overrides are not supported; use parent session permissions plus instructions.
- **Copilot permissions:** Omitting `edit` from `tools` blocks file edits; `execute` remains for inspection and can still change state via shell.
- **Skill paths:** Cursor → `.cursor/skills/<name>`. Codex → `.agents/skills/<name>` (plus optional `agents/openai.yaml`). Copilot → `.github/skills/<name>`.
- **Agent formats:** Cursor Markdown + YAML; Codex TOML `developer_instructions`; Copilot `.agent.md` profiles under `.github/agents/`.
- **No runtime claimed here:** This repo ships files and an installer only. Git repositories are the supported workspace boundary; non-Git version control is not currently supported. Client runtime behavior depends on your installed versions.

## Verification note

Run `bash tests/installers.sh` to check installation, reinstallation and preservation against disposable Git repositories. Runtime subagent/skill behavior inside Cursor, Codex, or Copilot is not verified by this repository's files alone.
