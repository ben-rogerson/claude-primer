#!/usr/bin/env bash
# Enforce size limits on Claude OS memory files. Emits warnings to stderr.
set -euo pipefail
shopt -s nullglob

check() {
  local file="$1" limit="$2"
  [[ -f "$file" ]] || return 0
  local lines; lines=$(wc -l < "$file" | tr -d ' ')
  if (( lines > limit )); then
    echo "WARN: $file is $lines lines (limit $limit) - prune or consolidate." >&2
  fi
}

check .claude/SESSION.md 30
check .claude/MEMORY.md 100
for f in .claude/memory/*.md; do check "$f" 50; done

exit 0
