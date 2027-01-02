#!/usr/bin/env bash
set -euo pipefail
SOURCE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP="$(mktemp -d)"
trap 'rm -rf "$TEMP"' EXIT
# Use a clean fixture so local optional defaults cannot change baseline tests.
original_source="$SOURCE"
SOURCE="$TEMP/source"
mkdir "$SOURCE"
cp -R "$original_source/adapters" "$original_source/agents" "$original_source/skills" "$original_source/install.sh" "$SOURCE/"
for check in cursor codex copilot; do rm -f "$SOURCE/adapters/$check/models.tsv"; done
git -C "$SOURCE" init -q
SKILLS=(design-work implement-task test-task review-task verify-task deliver-task start-project work-status)
ROLES=(architect developer test-writer code-reviewer test-reviewer)
for script in "$SOURCE/install.sh" "$SOURCE/adapters/lib.sh" "$SOURCE"/adapters/*/install.sh; do
  bash -n "$script"
done

for host in cursor codex copilot all; do
  target="$TEMP/$host"
  mkdir "$target"
  git -C "$target" init -q
  printf 'user project instructions\n' > "$target/AGENTS.md"
  printf 'user app\n' > "$target/app.txt"
  printf 'user gitignore\n' > "$target/.gitignore"
  git -C "$target" add AGENTS.md app.txt .gitignore
  mkdir -p "$target/.cursor/skills/unrelated"
  printf 'unrelated skill\n' > "$target/.cursor/skills/unrelated/SKILL.md"
  (cd "$target" && bash "$SOURCE/install.sh" "$host") > "$TEMP/first-$host.log"
  for check in cursor codex copilot; do
    case "$check" in
      cursor) agents=.cursor/agents; skills=.cursor/skills; suffix=.md ;;
      codex) agents=.codex/agents; skills=.agents/skills; suffix=.toml ;;
      copilot) agents=.github/agents; skills=.github/skills; suffix=.agent.md ;;
    esac
    if [[ "$host" == "$check" || "$host" == all ]]; then
      for role in "${ROLES[@]}"; do
        agent_file="$target/$agents/$role$suffix"
        test -s "$agent_file"
        description="$(awk -F '\t' -v name="$role" '$1 == name {print $2}' "$SOURCE/agents/descriptions.tsv")"
        test -n "$description"
        if [[ "$check" == codex ]]; then
          grep -Fxq "description = \"$description\"" "$agent_file"
          if grep -Eq '^(fork_turns|model|model_reasoning_effort)[[:space:]]*=' "$agent_file"; then exit 1; fi
        else
          grep -Fxq "description: \"$description\"" "$agent_file"
          if [[ "$check" == cursor ]]; then
            grep -Fxq 'model: inherit' "$agent_file"
          else
            ! grep -q '^model:' "$agent_file" || exit 1
          fi
        fi
      done
      for legacy in planner test-engineer; do
        test ! -e "$target/$agents/$legacy$suffix"
      done
      for skill in "${SKILLS[@]}"; do
        if [[ "$check" == codex ]]; then
          cmp "$SOURCE/skills/$skill/SKILL.md" "$target/$skills/$skill/SKILL.md"
        else
          grep -qx 'disable-model-invocation: true' "$target/$skills/$skill/SKILL.md"
          sed '/^disable-model-invocation: true$/d' "$target/$skills/$skill/SKILL.md" > "$TEMP/normalized-skill"
          cmp "$SOURCE/skills/$skill/SKILL.md" "$TEMP/normalized-skill"
        fi
        if [[ "$check" == codex ]]; then
          { cat "$SOURCE/skills/_shared/workflow-contract.md"; printf '\n'; cat "$SOURCE/adapters/codex/context-management.md"; } > "$TEMP/expected-codex-contract"
          cmp "$TEMP/expected-codex-contract" "$target/$skills/$skill/references/workflow-contract.md"
          grep -Fq 'fork_turns="none"' "$target/$skills/$skill/references/workflow-contract.md"
          if grep -q 'fork_turns' "$target/$skills/$skill/agents/openai.yaml"; then exit 1; fi
        else
          cmp "$SOURCE/skills/_shared/workflow-contract.md" "$target/$skills/$skill/references/workflow-contract.md"
          if grep -q 'fork_turns' "$target/$skills/$skill/references/workflow-contract.md"; then exit 1; fi
        fi
        # The common complexity and usage policies must reach every skill on every host.
        grep -Fxq '# Shared engineering workflow contract (v12)' "$target/$skills/$skill/references/workflow-contract.md"
        grep -Fxq '## Task complexity and routing' "$target/$skills/$skill/references/workflow-contract.md"
        for level in Simple Standard Complex Critical; do
          grep -Fq "| $level |" "$target/$skills/$skill/references/workflow-contract.md"
        done
        grep -Fxq '## Token usage reporting' "$target/$skills/$skill/references/workflow-contract.md"
        if [[ "$skill" == deliver-task ]]; then
          grep -Fxq '## Token Usage Report' "$target/$skills/$skill/SKILL.md"
        fi
        if [[ "$check" == codex ]]; then
          grep -Fxq '### Codex token usage evidence' "$target/$skills/$skill/references/workflow-contract.md"
          grep -q 'allow_implicit_invocation: false' "$target/$skills/$skill/agents/openai.yaml"
        fi
      done
    else
      test ! -d "$target/$agents"
    fi
  done
  git -C "$target" diff --quiet -- AGENTS.md app.txt .gitignore
  grep -qx 'unrelated skill' "$target/.cursor/skills/unrelated/SKILL.md"
  (cd "$target" && bash "$SOURCE/install.sh" "$host") > "$TEMP/reinstall-$host.log"
  ! grep -q ' wrote:' "$TEMP/reinstall-$host.log"
  echo "PASS $host install, isolation, preservation and idempotence"
done

# Refused update preserves divergent user file and unrelated skill.
file="$TEMP/all/.agents/skills/design-work/SKILL.md"
printf 'custom user content\n' > "$file"
(cd "$TEMP/all" && bash "$SOURCE/install.sh" codex </dev/null) > "$TEMP/conflict.log" 2>&1
grep -qx 'custom user content' "$file"
grep -q 'keep existing:' "$TEMP/conflict.log"
echo 'PASS divergent file preserved when overwrite declined'

# Existing legacy files may contain user edits: warn, preserve, and install new names.
for legacy in .cursor/agents/planner.md .cursor/agents/test-engineer.md .codex/agents/planner.toml .codex/agents/test-engineer.toml .github/agents/planner.agent.md .github/agents/test-engineer.agent.md; do
  printf 'legacy custom settings\n' > "$TEMP/all/$legacy"
done
(cd "$TEMP/all" && bash "$SOURCE/install.sh" all </dev/null) > "$TEMP/migrate.log" 2>&1
for legacy in .cursor/agents/planner.md .cursor/agents/test-engineer.md .codex/agents/planner.toml .codex/agents/test-engineer.toml .github/agents/planner.agent.md .github/agents/test-engineer.agent.md; do
  grep -Fxq 'legacy custom settings' "$TEMP/all/$legacy"
  grep -Fq "Legacy agent preserved: $TEMP/all/$legacy" "$TEMP/migrate.log"
done
echo 'PASS legacy role files preserved and migration warnings emitted'

# Installer refuses to run outside a Git repository and in its own source.
mkdir "$TEMP/not-git"
if (cd "$TEMP/not-git" && bash "$SOURCE/install.sh" all) >/dev/null 2>&1; then exit 1; fi
if (cd "$SOURCE" && bash "$SOURCE/install.sh" all) >/dev/null 2>&1; then exit 1; fi
echo 'PASS invalid target rejected'

# Optional model settings: source-wide rows, project replacements, explicit
# inheritance and native serialization. Never modify the input files.
model_source="$TEMP/model-source"
mkdir "$model_source"
cp -R "$SOURCE/adapters" "$SOURCE/agents" "$SOURCE/skills" "$SOURCE/install.sh" "$model_source/"
# Isolate this fixture from a developer's own optional source-wide configuration.
for check in cursor codex copilot; do rm -f "$model_source/adapters/$check/models.tsv"; done
printf 'architect\tvendor/model-v1\tmedium\ndeveloper\tgpt-6.2-sol\tmedium\n' > "$model_source/adapters/codex/models.tsv"
printf 'architect\tvendor/claude-opus-5[effort=high,variant=foo/bar]\ndeveloper\tclaude-sonnet-5\n' > "$model_source/adapters/cursor/models.tsv"
printf 'architect\tVendor/Claude Opus 5.5 (copilot)\ndeveloper\tClaude Sonnet 5.5 (copilot)\n' > "$model_source/adapters/copilot/models.tsv"
target="$TEMP/model-target"
mkdir -p "$target/.engineering/models"
git -C "$target" init -q
printf '# override entire role\r\ndeveloper\tinherit\r\ntest-writer\tgpt-6.2-sol\tlow\r\n' > "$target/.engineering/models/codex.tsv"
printf 'developer\tinherit\ntest-writer\tclaude-sonnet-5\n' > "$target/.engineering/models/cursor.tsv"
printf 'developer\tinherit\ncode-reviewer\tGPT-6.3 Astra (copilot)\n' > "$target/.engineering/models/copilot.tsv"
cp -R "$target/.engineering/models" "$TEMP/input-models"
(cd "$target" && bash "$model_source/install.sh" all) > "$TEMP/models.log"
grep -Fxq 'model = "vendor/model-v1"' "$target/.codex/agents/architect.toml"
grep -Fxq 'model_reasoning_effort = "medium"' "$target/.codex/agents/architect.toml"
! grep -Eq '^(model|model_reasoning_effort)[[:space:]]*=' "$target/.codex/agents/developer.toml" || exit 1
grep -Fxq 'model = "gpt-6.2-sol"' "$target/.codex/agents/test-writer.toml"
grep -Fxq 'model_reasoning_effort = "low"' "$target/.codex/agents/test-writer.toml"
grep -Fxq 'model: "vendor/claude-opus-5[effort=high,variant=foo/bar]"' "$target/.cursor/agents/architect.md"
grep -Fxq 'model: inherit' "$target/.cursor/agents/developer.md"
grep -Fxq 'model: "claude-sonnet-5"' "$target/.cursor/agents/test-writer.md"
grep -Fxq 'model: "Vendor/Claude Opus 5.5 (copilot)"' "$target/.github/agents/architect.agent.md"
! grep -q '^model:' "$target/.github/agents/developer.agent.md" || exit 1
grep -Fxq 'model: "GPT-6.3 Astra (copilot)"' "$target/.github/agents/code-reviewer.agent.md"
grep -Fxq 'readonly: true' "$target/.cursor/agents/architect.md"
grep -Fxq 'tools: ["read", "search", "execute"]' "$target/.github/agents/code-reviewer.agent.md"
grep -Fq 'Stage | Role | Agent ID | Model | Reasoning | Status | Outcome' "$target/.agents/skills/deliver-task/SKILL.md"
diff -r "$TEMP/input-models" "$target/.engineering/models"
(cd "$target" && bash "$model_source/install.sh" all) > "$TEMP/models-reinstall.log"
! grep -q ' wrote:' "$TEMP/models-reinstall.log" || exit 1
echo 'PASS optional model profiles, per-role overrides, inheritance and idempotence'

# Invalid data must fail before writing even the first selected host.
bad="$TEMP/invalid-model-target"
mkdir -p "$bad/.engineering/models"
git -C "$bad" init -q
for value in 'developer\tfoo\tmedium' 'unknown\tfoo' 'developer\tfoo\ndeveloper\tbar' 'developer\tfoo"'; do
  printf '%b\n' "$value" > "$bad/.engineering/models/copilot.tsv"
  if (cd "$bad" && bash "$model_source/install.sh" all) > "$TEMP/model-invalid.log" 2>&1; then exit 1; fi
  grep -q 'Invalid model configuration' "$TEMP/model-invalid.log"
  test ! -e "$bad/.cursor" && test ! -e "$bad/.codex" && test ! -e "$bad/.github"
done
# Bracket suffixes are Cursor-only; reject malformed suffixes and injection-like data.
for check in codex copilot; do
  printf 'developer\tvendor/model[effort=high]\n' > "$bad/.engineering/models/$check.tsv"
  if (cd "$bad" && bash "$model_source/install.sh" "$check") > "$TEMP/model-invalid.log" 2>&1; then exit 1; fi
  grep -q 'Invalid model configuration' "$TEMP/model-invalid.log"
  test ! -e "$bad/.cursor" && test ! -e "$bad/.codex" && test ! -e "$bad/.github"
done
for value in 'developer\tvendor/model[effort=high' 'developer\tvendor/model[effort=high;bad]' 'developer\tvendor/model[effort=high]extra' 'developer\t/vendor/model'; do
  printf '%b\n' "$value" > "$bad/.engineering/models/cursor.tsv"
  if (cd "$bad" && bash "$model_source/install.sh" cursor) > "$TEMP/model-invalid.log" 2>&1; then exit 1; fi
  grep -q 'Invalid model configuration' "$TEMP/model-invalid.log"
  test ! -e "$bad/.cursor"
done
printf 'developer\tgpt-6.2-sol\tinvalid\n' > "$bad/.engineering/models/codex.tsv"
if (cd "$bad" && bash "$model_source/install.sh" codex) > "$TEMP/model-invalid.log" 2>&1; then exit 1; fi
grep -q 'Invalid model configuration' "$TEMP/model-invalid.log"
test ! -e "$bad/.codex"
echo 'PASS invalid model configuration rejected before writes'
