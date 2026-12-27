#!/usr/bin/env bash
# Generate Codex-native agents and install shared engineering skills.
# Usage: install.sh <source_dir> <target_dir>
set -euo pipefail

SOURCE_DIR="${1:?source_dir required}"
TARGET_DIR="${2:?target_dir required}"

# shellcheck source=../lib.sh
source "$SOURCE_DIR/adapters/lib.sh"

require_shared_agents "$SOURCE_DIR"

AGENTS_DIR="$TARGET_DIR/.codex/agents"
SKILLS_DIR="$TARGET_DIR/.agents/skills"

mkdir -p "$AGENTS_DIR" "$SKILLS_DIR"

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
  "Read-only senior architect. Use to plan projects, decompose larger requests, or produce atomic task plans and acceptance criteria before coding."

write_codex_agent \
  "developer" \
  "Senior implementer for production code. Use only after an approved plan to implement in an isolated branch/worktree and report verification results."

write_codex_agent \
  "test-engineer" \
  "Senior test engineer. Use for approved test-only work or after implementation; write tests against acceptance criteria without changing production code."

write_codex_agent \
  "code-reviewer" \
  "Independent read-only code reviewer. Inspect an explicit actual diff against requirements and approved scope where available; report severity-ranked findings."

write_codex_agent \
  "test-reviewer" \
  "Independent read-only test quality reviewer. Use after testing to assess whether tests meaningfully cover requirements and would catch a broken implementation."

install_shared_skills "$SOURCE_DIR" "$SKILLS_DIR" codex

printf 'Codex adapter done.\n'
printf 'Agents: %s\n' "$AGENTS_DIR"
printf 'Skills: %s\n' "$SKILLS_DIR"
printf 'Note: Codex subagents inherit the parent sandbox; read-only roles rely on agent instructions.\n'
