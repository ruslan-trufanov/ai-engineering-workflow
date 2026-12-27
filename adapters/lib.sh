# Shared installer helpers for tool adapters.
# Intended to be sourced by install.sh / adapter scripts.

ask_overwrite() {
  local path="$1"
  local reply
  printf 'File differs from generated content: %s\n' "$path" >&2
  printf 'Overwrite? [y/N] ' >&2
  # Read from the terminal so prompts still work when content is piped on stdin.
  if [[ -r /dev/tty ]]; then
    read -r reply </dev/tty || return 1
  else
    read -r reply || return 1
  fi
  case "$reply" in
    y|Y|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}

# Copy stdin or a source file into dest, skipping identical content and
# prompting before overwriting divergent files. Never uses symlinks.
install_file() {
  local dest="$1"
  local src="${2:-}"
  local tmp
  tmp="$(mktemp "${TMPDIR:-/tmp}/ai-eng-workflow.XXXXXX")"

  if [[ -n "$src" ]]; then
    cat "$src" >"$tmp"
  else
    cat >"$tmp"
  fi

  mkdir -p "$(dirname "$dest")"

  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ -L "$dest" ]]; then
      printf 'Refusing to replace symlink: %s\n' "$dest" >&2
      rm -f "$tmp"
      return 1
    fi
    if cmp -s "$tmp" "$dest"; then
      printf '  skip (identical): %s\n' "$dest"
      rm -f "$tmp"
      return 0
    fi
    if ! ask_overwrite "$dest"; then
      printf '  keep existing: %s\n' "$dest"
      rm -f "$tmp"
      return 0
    fi
  fi

  # Prefer atomic replace when possible.
  if mv -f "$tmp" "$dest" 2>/dev/null; then
    :
  else
    cat "$tmp" >"$dest"
    rm -f "$tmp"
  fi
  printf '  wrote: %s\n' "$dest"
}

require_shared_agents() {
  local source_dir="$1"
  local agent
  for agent in planner developer test-engineer code-reviewer test-reviewer; do
    if [[ ! -f "$source_dir/agents/${agent}.md" ]]; then
      printf 'Missing shared agent definition: %s\n' "$source_dir/agents/${agent}.md" >&2
      return 1
    fi
  done
  if [[ ! -f "$source_dir/skills/ship-task/SKILL.md" ]]; then
    printf 'Missing shared skill: %s\n' "$source_dir/skills/ship-task/SKILL.md" >&2
    return 1
  fi
}
