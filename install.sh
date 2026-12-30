#!/usr/bin/env bash
# Install AI engineering workflow adapters into the current Git repository.
# Usage (from a target repo root):
#   /path/to/ai-engineering-workflow/install.sh cursor
#   /path/to/ai-engineering-workflow/install.sh codex
#   /path/to/ai-engineering-workflow/install.sh copilot
#   /path/to/ai-engineering-workflow/install.sh all
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: install.sh <cursor|codex|copilot|all>

Run from the root of a target Git repository. Installs native adapter
configuration generated from the shared agents/ and skills/ definitions.

  cursor   Install Cursor agents and engineering skills
  codex    Install Codex agents and engineering skills
  copilot  Install GitHub Copilot agents and engineering skills
  all      Install all adapters

Never modifies AGENTS.md, .gitignore, application source, unrelated
agents/skills, unrelated tool config, or Git configuration.
EOF
}

if [[ $# -ne 1 ]]; then
  usage >&2
  exit 2
fi

COMMAND="$1"
case "$COMMAND" in
  cursor|codex|copilot|all) ;;
  -h|--help|help)
    usage
    exit 0
    ;;
  *)
    printf 'Unknown command: %s\n\n' "$COMMAND" >&2
    usage >&2
    exit 2
    ;;
esac

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$(pwd)"

# shellcheck source=adapters/lib.sh
source "$SOURCE_DIR/adapters/lib.sh"

if [[ ! -d "$TARGET_DIR/.git" ]]; then
  printf 'Target is not a Git repository root (missing .git): %s\n' "$TARGET_DIR" >&2
  exit 1
fi

if [[ "$TARGET_DIR" -ef "$SOURCE_DIR" ]]; then
  printf 'Refusing to install into the workflow source repository itself.\n' >&2
  exit 1
fi

require_shared_agents "$SOURCE_DIR"

printf 'Source: %s\n' "$SOURCE_DIR"
printf 'Target: %s\n' "$TARGET_DIR"
printf '\n'

install_cursor=false
install_codex=false
install_copilot=false
case "$COMMAND" in
  cursor) install_cursor=true ;;
  codex) install_codex=true ;;
  copilot) install_copilot=true ;;
  all)
    install_cursor=true
    install_codex=true
    install_copilot=true
    ;;
esac

# Reject invalid settings for every selected host before writing any files.
if $install_cursor; then validate_model_configs "$SOURCE_DIR" "$TARGET_DIR" cursor; fi
if $install_codex; then validate_model_configs "$SOURCE_DIR" "$TARGET_DIR" codex; fi
if $install_copilot; then validate_model_configs "$SOURCE_DIR" "$TARGET_DIR" copilot; fi

if $install_cursor; then
  bash "$SOURCE_DIR/adapters/cursor/install.sh" "$SOURCE_DIR" "$TARGET_DIR"
  printf '\n'
fi

if $install_codex; then
  bash "$SOURCE_DIR/adapters/codex/install.sh" "$SOURCE_DIR" "$TARGET_DIR"
  printf '\n'
fi

if $install_copilot; then
  bash "$SOURCE_DIR/adapters/copilot/install.sh" "$SOURCE_DIR" "$TARGET_DIR"
  printf '\n'
fi

printf '%s\n' 'Installation summary'
printf '%s\n' '-------------------'
printf 'Command: %s\n' "$COMMAND"
printf 'Target:  %s\n' "$TARGET_DIR"
if $install_cursor; then
  printf 'Cursor agents:  %s/.cursor/agents\n' "$TARGET_DIR"
  printf 'Cursor skills:   %s/.cursor/skills\n' "$TARGET_DIR"
fi
if $install_codex; then
  printf 'Codex agents:   %s/.codex/agents\n' "$TARGET_DIR"
  printf 'Codex skills:    %s/.agents/skills\n' "$TARGET_DIR"
fi
if $install_copilot; then
  printf 'Copilot agents: %s/.github/agents\n' "$TARGET_DIR"
  printf 'Copilot skills:  %s/.github/skills\n' "$TARGET_DIR"
fi
printf '\nAGENTS.md was not modified.\n'
printf 'Re-run this installer to update previously installed agents and skills.\n'
