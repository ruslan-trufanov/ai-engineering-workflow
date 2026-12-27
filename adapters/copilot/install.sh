#!/usr/bin/env bash
# Generate GitHub Copilot-native agents and install the shared ship-task skill.
# Usage: install.sh <source_dir> <target_dir>
#
# Based on documented Copilot custom agent profiles and agent skills:
#   .github/agents/<name>.agent.md
#   .github/skills/<skill-name>/SKILL.md
set -euo pipefail

SOURCE_DIR="${1:?source_dir required}"
TARGET_DIR="${2:?target_dir required}"

# shellcheck source=../lib.sh
source "$SOURCE_DIR/adapters/lib.sh"

require_shared_agents "$SOURCE_DIR"

AGENTS_DIR="$TARGET_DIR/.github/agents"
SKILL_DIR="$TARGET_DIR/.github/skills/ship-task"

mkdir -p "$AGENTS_DIR" "$SKILL_DIR"

# Tool-specific metadata. Bodies come only from shared agents/*.md.
# Omit `model` so Copilot inherits the default/parent model.
# Restrict tools for read-only roles: no `edit` (documented tool alias).
# Writing roles omit `tools` so all available tools are enabled.
write_copilot_agent() {
  local name="$1"
  local description="$2"
  local tools_csv="${3:-}"
  local body="$SOURCE_DIR/agents/${name}.md"
  local dest="$AGENTS_DIR/${name}.agent.md"

  {
    printf '%s\n' '---'
    printf 'name: %s\n' "$name"
    printf 'description: "%s"\n' "$description"
    if [[ -n "$tools_csv" ]]; then
      printf 'tools: [%s]\n' "$tools_csv"
    fi
    printf '%s\n\n' '---'
    cat "$body"
  } | install_file "$dest"
}

printf 'Installing GitHub Copilot adapter into %s\n' "$TARGET_DIR"

# Read-only: read + search + execute (for inspection commands). No edit.
# execute can still mutate via shell; agent instructions forbid writes.
# Document this as partial native restriction + instruction-based limits.
write_copilot_agent \
  "planner" \
  "Read-only senior architect. Use to understand a request, inspect code, and produce a minimal implementation plan with acceptance criteria before any coding." \
  '"read", "search", "execute"'

write_copilot_agent \
  "developer" \
  "Senior implementer for production code. Use only after an approved plan to implement in an isolated branch/worktree and report verification results." \
  ""

write_copilot_agent \
  "test-engineer" \
  "Senior test engineer. Use after implementation to design and write automated tests against acceptance criteria in the same worktree without changing production code." \
  ""

write_copilot_agent \
  "code-reviewer" \
  "Independent read-only code reviewer. Use after implementation and testing to inspect the real diff against the approved plan and report severity-ranked findings." \
  '"read", "search", "execute"'

write_copilot_agent \
  "test-reviewer" \
  "Independent read-only test quality reviewer. Use after testing to assess whether tests meaningfully cover requirements and would catch a broken implementation." \
  '"read", "search", "execute"'

install_file "$SKILL_DIR/SKILL.md" "$SOURCE_DIR/skills/ship-task/SKILL.md"

printf 'Copilot adapter done.\n'
printf 'Agents: %s\n' "$AGENTS_DIR"
printf 'Skill:  %s\n' "$SKILL_DIR"
printf 'Note: omitting edit from tools blocks file edits; execute is still available for inspection and can mutate via shell — instructions forbid that for read-only roles.\n'
