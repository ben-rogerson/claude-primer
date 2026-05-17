#!/usr/bin/env bash
# Nag if any project file is newer than SESSION.md.
# (SESSION.md is gitignored, so git diff can't detect change - use mtime.)
# Excludes noise dirs to avoid false triggers from dependency installs, builds, etc.
set -euo pipefail

[[ -f .claude/SESSION.md ]] || exit 0

newer=$(find . -type f \
  -not -path './.claude/*' \
  -not -path './.git/*' \
  -not -path './node_modules/*' \
  -not -path './dist/*' \
  -not -path './build/*' \
  -not -path './.next/*' \
  -not -path './.astro/*' \
  -not -path './.wrangler/*' \
  -newer .claude/SESSION.md 2>/dev/null | head -1 || true)

if [[ -n "$newer" ]]; then
  echo "REMINDER: SESSION.md wasn't updated this session. Add what you finished and what's next." >&2
fi
