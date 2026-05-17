#!/usr/bin/env bash
# Test that install.sh scaffolds a project correctly and is idempotent.
set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/install.sh"
TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

cd "$TMPDIR"

# Run scaffolder with custom name and one-liner
bash "$SCRIPT" "test-project" "A project for testing the scaffolder" >/dev/null

# Verify expected files exist
expected=(
  "CLAUDE.md"
  ".claude/SESSION.md"
  ".claude/MEMORY.md"
  ".claude/settings.json"
  ".claude/hooks/check-size.sh"
  ".claude/hooks/session-checkpoint.sh"
)
for f in "${expected[@]}"; do
  if [[ ! -e "$f" ]]; then
    echo "FAIL: expected $f to exist"
    exit 1
  fi
done

# Verify placeholders were substituted in CLAUDE.md
if ! grep -q "^# test-project" CLAUDE.md; then
  echo "FAIL: PROJECT_NAME placeholder not substituted"
  exit 1
fi
if ! grep -q "A project for testing the scaffolder" CLAUDE.md; then
  echo "FAIL: ONE_LINER placeholder not substituted"
  exit 1
fi

# Verify hooks are executable
for h in .claude/hooks/*.sh; do
  if [[ ! -x "$h" ]]; then
    echo "FAIL: $h is not executable"
    exit 1
  fi
done

# Idempotency: run again, should skip everything
output=$(bash "$SCRIPT" "test-project" "A project for testing the scaffolder" 2>&1)
if ! echo "$output" | grep -q "skip"; then
  echo "FAIL: expected idempotent run to skip existing files"
  echo "Got: $output"
  exit 1
fi

# Verify CLAUDE.md content unchanged on second run
if ! grep -q "^# test-project" CLAUDE.md; then
  echo "FAIL: CLAUDE.md content corrupted on re-run"
  exit 1
fi

# Verify .gitignore handling: scaffolder appends only when .gitignore exists
touch .gitignore
bash "$SCRIPT" >/dev/null  # third run, now with .gitignore present
if ! grep -q "^\.claude/SESSION\.md$" .gitignore; then
  echo "FAIL: .gitignore not updated with SESSION.md"
  exit 1
fi

# Re-run to verify gitignore isn't duplicated
bash "$SCRIPT" >/dev/null
count=$(grep -c "^\.claude/SESSION\.md$" .gitignore)
if (( count != 1 )); then
  echo "FAIL: .gitignore entry duplicated ($count copies)"
  exit 1
fi

echo "PASS: all scaffold scenarios"

# Special character safety: PROJECT_NAME with /, ONE_LINER with &
TMPDIR2=$(mktemp -d)
cd "$TMPDIR2"
bash "$SCRIPT" "foo/bar" "Tools & helpers for stuff" >/dev/null

if ! grep -qF "# foo/bar - Claude project context" CLAUDE.md; then
  echo "FAIL: PROJECT_NAME with / not preserved literally"
  echo "CLAUDE.md head:"
  head -3 CLAUDE.md
  rm -rf "$TMPDIR2"
  exit 1
fi

if ! grep -qF "Tools & helpers for stuff" CLAUDE.md; then
  echo "FAIL: ONE_LINER with & not preserved literally"
  echo "CLAUDE.md head:"
  head -3 CLAUDE.md
  rm -rf "$TMPDIR2"
  exit 1
fi

rm -rf "$TMPDIR2"
echo "PASS: special characters handled safely"
