#!/usr/bin/env bash
# Install the roundtable skill for Claude Code (user scope). Safe to re-run.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
CLAUDE="$HOME/.claude"
DATA="$CLAUDE/roundtable"

# Check everything before changing anything.
check() {  # check <target> <linkpath>
  if [ -L "$2" ]; then
    [ "$(readlink "$2")" = "$1" ] || { echo "Refusing to replace a link to somewhere else: $2"; exit 1; }
  elif [ -e "$2" ]; then
    echo "Refusing to overwrite existing file: $2 (move it away first)"; exit 1
  fi
}
check "$SRC/skill" "$CLAUDE/skills/roundtable"
for f in "$SRC"/agents/rt-*.md; do check "$f" "$CLAUDE/agents/$(basename "$f")"; done

mkdir -p "$CLAUDE/skills" "$CLAUDE/agents" "$DATA"
ln -sfn "$SRC/skill" "$CLAUDE/skills/roundtable"
for f in "$SRC"/agents/rt-*.md; do ln -sfn "$f" "$CLAUDE/agents/$(basename "$f")"; done
[ -f "$DATA/preferences.md" ] || cp "$SRC/preferences.example.md" "$DATA/preferences.md"

echo "Installed. Keep this folder where it is: the install is symlinks to it."
echo "Customize region (default: North America), language, model, and lineup in:"
echo "  $DATA/preferences.md"
echo "Restart Claude Code, then try:  /roundtable <topic>"
