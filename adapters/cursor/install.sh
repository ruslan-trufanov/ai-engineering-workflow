#!/usr/bin/env bash
# Generate Cursor-native agents and install shared engineering skills.
# Usage: install.sh <source_dir> <target_dir>
set -euo pipefail

SOURCE_DIR="${1:?source_dir required}"
TARGET_DIR="${2:?target_dir required}"

# shellcheck source=../lib.sh
source "$SOURCE_DIR/adapters/lib.sh"

require_shared_agents "$SOURCE_DIR"
validate_model_configs "$SOURCE_DIR" "$TARGET_DIR" cursor

AGENTS_DIR="$TARGET_DIR/.cursor/agents"
SKILLS_DIR="$TARGET_DIR/.cursor/skills"

mkdir -p "$AGENTS_DIR" "$SKILLS_DIR"
warn_legacy_agent_names "$AGENTS_DIR" .md

# Tool-specific metadata. Bodies come only from shared agents/*.md.
# Model settings are adapter-local and default to inherit.
# readonly: native Cursor permission enforcement where supported.
write_cursor_agent() {
  local name="$1"
  local description
  description="$(agent_description "$SOURCE_DIR" "$name")"
  local readonly="$2"
  local model effort
  IFS=$'\t' read -r model effort < <(role_model_settings "$SOURCE_DIR" "$TARGET_DIR" cursor "$name")
  local body="$SOURCE_DIR/agents/${name}.md"
  local dest="$AGENTS_DIR/${name}.md"

  {
    printf '%s\n' '---'
    printf 'name: %s\n' "$name"
    printf 'description: "%s"\n' "$description"
    if [[ "$model" == inherit ]]; then
      printf 'model: inherit\n'
    else
      printf 'model: "%s"\n' "$model"
    fi
    printf 'readonly: %s\n' "$readonly"
    printf '%s\n\n' '---'
    cat "$body"
  } | install_file "$dest"
}

printf 'Installing Cursor adapter into %s\n' "$TARGET_DIR"

write_cursor_agent \
  "architect" \
  "true"

write_cursor_agent \
  "developer" \
  "false"

write_cursor_agent \
  "test-writer" \
  "false"

write_cursor_agent \
  "code-reviewer" \
  "true"

write_cursor_agent \
  "test-reviewer" \
  "true"

install_shared_skills "$SOURCE_DIR" "$SKILLS_DIR" cursor

printf 'Cursor adapter done.\n'
printf 'Agents: %s\n' "$AGENTS_DIR"
printf 'Skills: %s\n' "$SKILLS_DIR"
