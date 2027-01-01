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

# Shared discovery descriptions; adapters must not define workflow policy.
agent_description() {
  local source_dir="$1" name="$2"
  awk -F '\t' -v name="$name" '$1 == name && NF == 2 && length($2) > 0 { print $2; found++ } END { if (found != 1) exit 1 }' "$source_dir/agents/descriptions.tsv"
}

# Optional adapter-local model policy; data only, never source it as shell.
# A project row replaces the entire matching source row. Missing rows inherit.
validate_model_config() {
  local host="$1" path="$2"
  [[ -e "$path" || -L "$path" ]] || return 0
  if [[ ! -f "$path" || ! -r "$path" ]]; then
    printf 'Unreadable model configuration: %s\n' "$path" >&2
    return 1
  fi
  # Escape regex delimiters even inside character classes for BSD/macOS awk.
  LC_ALL=C awk -F '\t' -v host="$host" '
    { sub(/\r$/, "") }
    /^[[:space:]]*($|#)/ { next }
    {
      if ($1 !~ /^(architect|developer|test-writer|code-reviewer|test-reviewer)$/ ||
          seen[$1]++ || NF < 2 || NF > 3 ||
          $2 !~ /^[[:alnum:]][[:alnum:] ._:\/()+-]*(\[[[:alnum:]_,=.\/-]*\])?$/ ||
          (host != "cursor" && $2 ~ /\[/) ||
          (NF == 3 && (host != "codex" ||
              $3 !~ /^(none|minimal|low|medium|high|xhigh|max)$/))) {
        printf "Invalid model configuration: %s:%d (role, model, optional Codex effort)\n", FILENAME, FNR > "/dev/stderr"
        invalid = 1
      }
    }
    END { if (invalid) exit 1 }
  ' "$path"
}

validate_model_configs() {
  local source_dir="$1" target_dir="$2" host="$3"
  validate_model_config "$host" "$source_dir/adapters/$host/models.tsv" &&
    validate_model_config "$host" "$target_dir/.engineering/models/$host.tsv"
}

# Emit model and optional effort as TSV. Default to inherit when omitted.
role_model_settings() {
  local source_dir="$1" target_dir="$2" host="$3" role="$4"
  local path row
  for path in "$target_dir/.engineering/models/$host.tsv" "$source_dir/adapters/$host/models.tsv"; do
    [[ -f "$path" ]] || continue
    row="$(awk -F '\t' -v role="$role" '
      { sub(/\r$/, "") }
      $1 == role { print $2 "\t" $3; exit }
    ' "$path")"
    if [[ -n "$row" ]]; then
      printf '%s\n' "$row"
      return
    fi
  done
  printf 'inherit\t\n'
}

# Renaming a role must not silently remove user-customized agent files.
warn_legacy_agent_names() {
  local agents_dir="$1" suffix="$2" old path
  for old in planner test-engineer; do
    path="$agents_dir/$old$suffix"
    if [[ -e "$path" || -L "$path" ]]; then
      printf 'Legacy agent preserved: %s; migrate any custom settings to the renamed role, then retire the legacy file manually.\n' "$path" >&2
    fi
  done
}

require_shared_agents() {
  local source_dir="$1"
  local agent
  for agent in architect developer test-writer code-reviewer test-reviewer; do
    if [[ ! -f "$source_dir/agents/${agent}.md" ]] || ! agent_description "$source_dir" "$agent" >/dev/null; then
      printf 'Missing shared agent definition: %s\n' "$source_dir/agents/${agent}.md" >&2
      return 1
    fi
  done
  local skill
  for skill in design-work implement-task test-task review-task verify-task deliver-task start-project work-status; do
    if [[ ! -f "$source_dir/skills/$skill/SKILL.md" ]]; then
      printf 'Missing shared skill: %s\n' "$source_dir/skills/$skill/SKILL.md" >&2
      return 1
    fi
  done
  if [[ ! -f "$source_dir/skills/_shared/workflow-contract.md" ]]; then
    printf 'Missing shared workflow contract.\n' >&2
    return 1
  fi
}

# Install each canonical skill, plus the shared reference generated from one
# source. Native adapters may append host-specific invocation guidance.
install_shared_skills() {
  local source_dir="$1"
  local skills_dir="$2"
  local host="$3"
  local file name dest
  local codex_appendix="$source_dir/adapters/codex/context-management.md"
  if [[ "$host" == codex && ! -f "$codex_appendix" ]]; then
    printf 'Missing Codex delegation adapter: %s\n' "$codex_appendix" >&2
    return 1
  fi
  for file in "$source_dir"/skills/*/SKILL.md; do
    [[ -f "$file" && ! -L "$file" ]] || return 1
    name="$(basename "$(dirname "$file")")"
    case "$name" in
      *[!a-z0-9-]*|''|-*) printf 'Invalid skill name: %s\n' "$name" >&2; return 1 ;;
    esac
    dest="$skills_dir/$name"
    if [[ "$host" == codex ]]; then
      install_file "$dest/SKILL.md" "$file"
    else
      # Explicit command invocation is host metadata, not shared skill logic.
      awk 'BEGIN { n=0 } /^---$/ { n++; if (n==2) print "disable-model-invocation: true" } { print }' "$file" |
        install_file "$dest/SKILL.md"
    fi
    if [[ "$host" == codex ]]; then
      {
        cat "$source_dir/skills/_shared/workflow-contract.md"
        printf '\n'
        cat "$codex_appendix"
      } | install_file "$dest/references/workflow-contract.md"
    else
      install_file "$dest/references/workflow-contract.md" "$source_dir/skills/_shared/workflow-contract.md"
    fi
    if [[ "$host" == codex ]]; then
      {
        printf 'interface:\n'
        printf '  display_name: "%s"\n' "$name"
        printf '  short_description: "Run the %s engineering skill."\n' "$name"
        printf '  default_prompt: "Run %s for this request."\n' "$name"
        printf 'policy:\n  allow_implicit_invocation: false\n'
      } | install_file "$dest/agents/openai.yaml"
    fi
  done
}
