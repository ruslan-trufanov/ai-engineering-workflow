#!/usr/bin/env bash
# Generate GitHub Copilot-native agents and install shared engineering skills.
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
validate_model_configs "$SOURCE_DIR" "$TARGET_DIR" copilot

AGENTS_DIR="$TARGET_DIR/.github/agents"
SKILLS_DIR="$TARGET_DIR/.github/skills"

mkdir -p "$AGENTS_DIR" "$SKILLS_DIR"
warn_legacy_agent_names "$AGENTS_DIR" .agent.md

# Tool-specific metadata. Bodies come only from shared agents/*.md.
# Omit model unless an adapter-local setting selects one.
# Restrict tools for read-only roles: no `edit` (documented tool alias).
# Writing roles omit `tools` so all available tools are enabled.
write_copilot_agent() {
  local name="$1"
  local description
  description="$(agent_description "$SOURCE_DIR" "$name")"
  local tools_csv="${2:-}"
  local model effort
  IFS=$'\t' read -r model effort < <(role_model_settings "$SOURCE_DIR" "$TARGET_DIR" copilot "$name")
  local body="$SOURCE_DIR/agents/${name}.md"
  local dest="$AGENTS_DIR/${name}.agent.md"

  {
    printf '%s\n' '---'
    printf 'name: %s\n' "$name"
    printf 'description: "%s"\n' "$description"
    if [[ "$model" != inherit ]]; then
      printf 'model: "%s"\n' "$model"
    fi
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
  "architect" \
  '"read", "search", "execute"'

write_copilot_agent \
  "developer" \
  ""

write_copilot_agent \
  "test-writer" \
  ""

write_copilot_agent \
  "code-reviewer" \
  '"read", "search", "execute"'

write_copilot_agent \
  "test-reviewer" \
  '"read", "search", "execute"'

install_shared_skills "$SOURCE_DIR" "$SKILLS_DIR" copilot

printf 'Copilot adapter done.\n'
printf 'Agents: %s\n' "$AGENTS_DIR"
printf 'Skills: %s\n' "$SKILLS_DIR"
printf 'Note: omitting edit from tools blocks file edits; execute is still available for inspection and can mutate via shell — instructions forbid that for read-only roles.\n'
