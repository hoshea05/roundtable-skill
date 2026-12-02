#!/usr/bin/env bash
# Remove only the symlinks that point into this folder. Preferences are kept.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
for l in "$HOME/.claude/skills/roundtable" "$HOME"/.claude/agents/rt-*.md; do
  if [ -L "$l" ]; then
    case "$(readlink "$l")" in "$SRC"/*) rm "$l"; echo "removed $l";; esac
  fi
done
echo "Kept $HOME/.claude/roundtable/preferences.md (delete it yourself if unwanted)."
