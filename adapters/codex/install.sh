#!/usr/bin/env bash
# Generate Codex-native agents and install the shared ship-task skill.
# Usage: install.sh <source_dir> <target_dir>
set -euo pipefail

SOURCE_DIR="${1:?source_dir required}"
TARGET_DIR="${2:?target_dir required}"

# shellcheck source=../lib.sh
source "$SOURCE_DIR/adapters/lib.sh"

require_shared_agents "$SOURCE_DIR"

AGENTS_DIR="$TARGET_DIR/.codex/agents"
SKILL_DIR="$TARGET_DIR/.agents/skills/ship-task"
OPENAI_META_DIR="$SKILL_DIR/agents"

mkdir -p "$AGENTS_DIR" "$SKILL_DIR" "$OPENAI_META_DIR"

# Codex custom agent files cannot set sandbox_mode / approval_policy.
# Read-only behavior for planner and reviewers is instruction-based only.
# Omit model fields so agents inherit the parent session model.
write_codex_agent() {
  local name="$1"
  local description="$2"
  local body="$SOURCE_DIR/agents/${name}.md"
  local dest="$AGENTS_DIR/${name}.toml"
  local tmp

  if grep -q '"""' "$body"; then
    printf 'Agent body contains """ which breaks TOML generation: %s\n' "$body" >&2
    return 1
  fi

  tmp="$(mktemp "${TMPDIR:-/tmp}/ai-eng-workflow.XXXXXX")"
  {
    printf 'name = "%s"\n' "$name"
    printf 'description = "%s"\n' "$description"
    printf 'developer_instructions = """\n'
    cat "$body"
    printf '\n"""\n'
  } >"$tmp"

  install_file "$dest" "$tmp"
  rm -f "$tmp"
}

printf 'Installing Codex adapter into %s\n' "$TARGET_DIR"

write_codex_agent \
  "planner" \
  "Read-only senior architect. Use to understand a request, inspect code, and produce a minimal implementation plan with acceptance criteria before any coding."

write_codex_agent \
  "developer" \
  "Senior implementer for production code. Use only after an approved plan to implement in an isolated branch/worktree and report verification results."

write_codex_agent \
  "test-engineer" \
  "Senior test engineer. Use after implementation to design and write automated tests against acceptance criteria in the same worktree without changing production code."

write_codex_agent \
  "code-reviewer" \
  "Independent read-only code reviewer. Use after implementation and testing to inspect the real diff against the approved plan and report severity-ranked findings."

write_codex_agent \
  "test-reviewer" \
  "Independent read-only test quality reviewer. Use after testing to assess whether tests meaningfully cover requirements and would catch a broken implementation."

install_file "$SKILL_DIR/SKILL.md" "$SOURCE_DIR/skills/ship-task/SKILL.md"

# Codex-specific skill UI / invocation policy (documented optional metadata).
install_file "$OPENAI_META_DIR/openai.yaml" <<'EOF'
interface:
  display_name: "Ship Task"
  short_description: "Gated plan → implement → test → review workflow with approval checkpoints."
  default_prompt: "Run ship-task for this request."

policy:
  allow_implicit_invocation: false
EOF

printf 'Codex adapter done.\n'
printf 'Agents: %s\n' "$AGENTS_DIR"
printf 'Skill:  %s\n' "$SKILL_DIR"
printf 'Note: Codex subagents inherit the parent sandbox; read-only roles rely on agent instructions.\n'
