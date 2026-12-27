#!/usr/bin/env bash
# Generate Cursor-native agents and install shared engineering skills.
# Usage: install.sh <source_dir> <target_dir>
set -euo pipefail

SOURCE_DIR="${1:?source_dir required}"
TARGET_DIR="${2:?target_dir required}"

# shellcheck source=../lib.sh
source "$SOURCE_DIR/adapters/lib.sh"

require_shared_agents "$SOURCE_DIR"

AGENTS_DIR="$TARGET_DIR/.cursor/agents"
SKILLS_DIR="$TARGET_DIR/.cursor/skills"

mkdir -p "$AGENTS_DIR" "$SKILLS_DIR"

# Tool-specific metadata. Bodies come only from shared agents/*.md.
# model: inherit — no hardcoded model identifiers.
# readonly: native Cursor permission enforcement where supported.
write_cursor_agent() {
  local name="$1"
  local description="$2"
  local readonly="$3"
  local body="$SOURCE_DIR/agents/${name}.md"
  local dest="$AGENTS_DIR/${name}.md"

  {
    printf '%s\n' '---'
    printf 'name: %s\n' "$name"
    printf 'description: "%s"\n' "$description"
    printf 'model: inherit\n'
    printf 'readonly: %s\n' "$readonly"
    printf '%s\n\n' '---'
    cat "$body"
  } | install_file "$dest"
}

printf 'Installing Cursor adapter into %s\n' "$TARGET_DIR"

write_cursor_agent \
  "planner" \
  "Read-only senior architect. Use to plan projects, decompose larger requests, or produce atomic task plans and acceptance criteria before coding." \
  "true"

write_cursor_agent \
  "developer" \
  "Senior implementer for production code. Use only after an approved plan to implement in an isolated branch/worktree and report verification results." \
  "false"

write_cursor_agent \
  "test-engineer" \
  "Senior test engineer. Use for approved test-only work or after implementation; write tests against acceptance criteria without changing production code." \
  "false"

write_cursor_agent \
  "code-reviewer" \
  "Independent read-only code reviewer. Inspect an explicit actual diff against requirements and approved scope where available; report severity-ranked findings." \
  "true"

write_cursor_agent \
  "test-reviewer" \
  "Independent read-only test quality reviewer. Use after testing to assess whether tests meaningfully cover requirements and would catch a broken implementation." \
  "true"

install_shared_skills "$SOURCE_DIR" "$SKILLS_DIR" cursor

printf 'Cursor adapter done.\n'
printf 'Agents: %s\n' "$AGENTS_DIR"
printf 'Skills: %s\n' "$SKILLS_DIR"
