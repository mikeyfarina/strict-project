#!/bin/bash
set -euo pipefail

# Read JSON input from stdin (Claude Code hooks receive input via stdin)
INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // ""')

# Only gate git commit commands
if [[ "$COMMAND" != *"git commit"* ]]; then
  exit 0
fi

cd "$CLAUDE_PROJECT_DIR"

echo "Running pre-commit checks..." >&2

# Ensure node_modules are installed before running checks
if [ ! -x "./node_modules/.bin/biome" ]; then
  echo "BLOCKED: node_modules not installed. Run your package manager's install command first." >&2
  exit 2
fi

# Get staged file lists once upfront
STAGED_FILES=$(git diff --cached --name-only --diff-filter=d -- '*.ts' '*.tsx' '*.js' '*.jsx' || true)
STAGED=$(git diff --cached --name-only)

if [ -z "$STAGED" ]; then
  echo "No staged files — skipping checks." >&2
  exit 0
fi

# --- Biome fix + restage (must complete before verification) ---
BIOME_NEEDS_VERIFY=false
if [ -n "$STAGED_FILES" ]; then
  if ! echo "$STAGED_FILES" | xargs ./node_modules/.bin/biome check --write --unsafe --no-errors-on-unmatched >/dev/null 2>&1; then
    BIOME_NEEDS_VERIFY=true
  fi
  echo "$STAGED_FILES" | xargs git add
fi

# --- Launch all checks in parallel ---
CHECK_TMPDIR=$(mktemp -d)
trap 'rm -rf "$CHECK_TMPDIR"' EXIT
PIDS=()
LABELS=()
OUTFILES=()

# Biome verify (only if fix pass had remaining issues)
if [[ "$BIOME_NEEDS_VERIFY" == "true" ]]; then
  (echo "$STAGED_FILES" | xargs ./node_modules/.bin/biome ci --no-errors-on-unmatched >"$CHECK_TMPDIR/biome.out" 2>&1) &
  PIDS+=($!)
  LABELS+=("Biome found issues that could not be auto-fixed. Fix them manually before committing.")
  OUTFILES+=("$CHECK_TMPDIR/biome.out")
fi

# TypeScript type check
(./node_modules/.bin/tsc --noEmit >"$CHECK_TMPDIR/tsc.out" 2>&1) &
PIDS+=($!)
LABELS+=("TypeScript found type errors. Fix them before committing.")
OUTFILES+=("$CHECK_TMPDIR/tsc.out")

# --- Wait for all and collect results ---
FAILED=false
for i in "${!PIDS[@]}"; do
  if ! wait "${PIDS[$i]}"; then
    echo "BLOCKED: ${LABELS[$i]}" >&2
    if [ -f "${OUTFILES[$i]}" ] && [ -s "${OUTFILES[$i]}" ]; then
      cat "${OUTFILES[$i]}" >&2
    fi
    FAILED=true
  fi
done

if [[ "$FAILED" == "true" ]]; then
  exit 2
fi

echo "All pre-commit checks passed." >&2
