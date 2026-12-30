#!/usr/bin/env bash
# Generate Codex-native agents and install shared engineering skills.
# Usage: install.sh <source_dir> <target_dir>
set -euo pipefail

SOURCE_DIR="${1:?source_dir required}"
TARGET_DIR="${2:?target_dir required}"

# shellcheck source=../lib.sh
source "$SOURCE_DIR/adapters/lib.sh"

require_shared_agents "$SOURCE_DIR"
validate_model_configs "$SOURCE_DIR" "$TARGET_DIR" codex

AGENTS_DIR="$TARGET_DIR/.codex/agents"
SKILLS_DIR="$TARGET_DIR/.agents/skills"

mkdir -p "$AGENTS_DIR" "$SKILLS_DIR"
warn_legacy_agent_names "$AGENTS_DIR" .toml

# Codex custom agent files cannot set sandbox_mode / approval_policy.
# Read-only behavior for architect and reviewers is instruction-based only.
# Optional model settings are resolved per role; omitted fields inherit.
write_codex_agent() {
  local name="$1"
  local description
  description="$(agent_description "$SOURCE_DIR" "$name")"
  local model effort
  IFS=$'\t' read -r model effort < <(role_model_settings "$SOURCE_DIR" "$TARGET_DIR" codex "$name")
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
    if [[ "$model" != inherit ]]; then
      printf 'model = "%s"\n' "$model"
    fi
    if [[ -n "$effort" ]]; then
      printf 'model_reasoning_effort = "%s"\n' "$effort"
    fi
    printf 'developer_instructions = """\n'
    cat "$body"
    printf '\n"""\n'
  } >"$tmp"

  install_file "$dest" "$tmp"
  rm -f "$tmp"
}

printf 'Installing Codex adapter into %s\n' "$TARGET_DIR"

write_codex_agent \
  "architect"

write_codex_agent \
  "developer"

write_codex_agent \
  "test-writer"

write_codex_agent \
  "code-reviewer"

write_codex_agent \
  "test-reviewer"

install_shared_skills "$SOURCE_DIR" "$SKILLS_DIR" codex

printf 'Codex adapter done.\n'
printf 'Agents: %s\n' "$AGENTS_DIR"
printf 'Skills: %s\n' "$SKILLS_DIR"
printf 'Note: Codex subagents inherit the parent sandbox; read-only roles rely on agent instructions.\n'
