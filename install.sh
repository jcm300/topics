#!/usr/bin/env bash
#
# Set up the topic tool on this machine: topic folders, skill links and
# agent rules for every supported agent that is installed. Safe to re-run;
# run it again after installing a new agent.

set -euo pipefail

TOPICS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SKILL_DIR="$TOPICS_DIR/.skills/topic"
RULE_MARKER='Topic Tracking Convention'
RULE='
## Topic Tracking Convention
- Active topics live in `~/Topics/open/` and resolved topics in `~/Topics/archive/`.
- Use the `topic` skill whenever I mention an ongoing topic, ask to resume work, checkpoint progress, or mark a topic resolved.
'

# The skill and rule refer to ~/Topics, so the repo must live there.
if [[ "$TOPICS_DIR" != "$(cd "$HOME" && pwd -P)/Topics" ]]; then
  echo "Error: clone this repo to ~/Topics (found at $TOPICS_DIR)." >&2
  exit 1
fi

if [[ ! -f "$SKILL_DIR/SKILL.md" ]]; then
  echo "Error: $SKILL_DIR/SKILL.md is missing." >&2
  exit 1
fi

has() {
  command -v "$1" >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/$1" ]]
}

link_skill() {
  local link="$1"

  mkdir -p "$(dirname "$link")"

  # Never replace a real folder someone put there by hand.
  if [[ -e "$link" && ! -L "$link" ]]; then
    echo "  ! $link exists and is not a symlink; left as is"
    return
  fi

  ln -sfn "$SKILL_DIR" "$link"
  echo "  linked $link"
}

add_rule() {
  local file="$1"

  mkdir -p "$(dirname "$file")"

  if grep -qs "$RULE_MARKER" "$file"; then
    echo "  rule already in $file"
    return
  fi

  printf '%s' "$RULE" >> "$file"
  echo "  added rule to $file"
}

mkdir -p "$TOPICS_DIR/open" "$TOPICS_DIR/archive"
echo "Topic folders: $TOPICS_DIR/open, $TOPICS_DIR/archive"

if has claude; then
  echo "Claude Code:"
  link_skill "$HOME/.claude/skills/topic"
  add_rule "$HOME/.claude/CLAUDE.md"
else
  echo "Claude Code: not installed, skipped"
fi

if has agy; then
  echo "Antigravity:"
  link_skill "$HOME/.agents/skills/topic"
  add_rule "$HOME/.gemini/GEMINI.md"
else
  echo "Antigravity: not installed, skipped"
fi

if has codex; then
  echo "Codex:"
  link_skill "$HOME/.agents/skills/topic"
  add_rule "$HOME/.codex/AGENTS.md"
else
  echo "Codex: not installed, skipped"
fi

if has code; then
  echo "VS Code:"
  code --install-extension yzhang.markdown-all-in-one >/dev/null
  echo "  Markdown All in One installed"
else
  echo "VS Code: not installed, skipped"
fi
