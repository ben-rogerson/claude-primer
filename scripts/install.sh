#!/usr/bin/env bash
# Install claude-primer into the current directory.
# Usage: cd ~/Projects/new-thing && /path/to/claude-primer/scripts/install.sh [project-name] [one-liner]
set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "$0")/../template" && pwd)"
PROJECT_NAME="${1:-$(basename "$PWD")}"
ONE_LINER="${2:-TODO: describe this project in one sentence}"

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  echo "ERROR: template dir not found: $TEMPLATE_DIR" >&2
  exit 1
fi

copy_if_missing() {
  local src="$1" dst="$2"
  if [[ -e "$dst" ]]; then
    echo "skip  $dst (exists)"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  echo "wrote $dst"
}

# Root CLAUDE.md with placeholder substitution (python3 for safe literal substitution)
if [[ ! -e CLAUDE.md ]]; then
  PROJECT_NAME="$PROJECT_NAME" ONE_LINER="$ONE_LINER" \
    python3 -c '
import os, sys
content = open(sys.argv[1]).read()
content = content.replace("{{PROJECT_NAME}}", os.environ["PROJECT_NAME"])
content = content.replace("{{ONE_LINER}}", os.environ["ONE_LINER"])
sys.stdout.write(content)
' "$TEMPLATE_DIR/CLAUDE.md" > CLAUDE.md
  echo "wrote CLAUDE.md"
else
  echo "skip  CLAUDE.md (exists)"
fi

# .claude/ tree
while IFS= read -r -d '' src; do
  rel="${src#$TEMPLATE_DIR/}"
  copy_if_missing "$src" "$rel"
done < <(find "$TEMPLATE_DIR/.claude" -type f -print0)

# Ensure memory/ dir exists
mkdir -p .claude/memory

# Make hooks executable
chmod +x .claude/hooks/*.sh 2>/dev/null || true

# Append SESSION.md to .gitignore if not present
if [[ -f .gitignore ]]; then
  if ! grep -q "^\.claude/SESSION\.md$" .gitignore; then
    echo ".claude/SESSION.md" >> .gitignore
    echo "added .claude/SESSION.md to .gitignore"
  fi
fi

echo
echo "Done. Next: open CLAUDE.md, fill in placeholders, add your first decision to .claude/MEMORY.md."
