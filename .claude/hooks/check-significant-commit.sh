#!/bin/bash
# Check if a recent commit warrants CLAUDE.md updates
# Called after git commit commands

# Get the last commit's changed files
CHANGED_FILES=$(git diff-tree --no-commit-id --name-only -r HEAD 2>/dev/null)

if [ -z "$CHANGED_FILES" ]; then
  exit 0
fi

# Count changes
NEW_FILES=$(echo "$CHANGED_FILES" | wc -l | tr -d ' ')
NEW_DIRS=$(echo "$CHANGED_FILES" | xargs -I {} dirname {} | sort -u | wc -l | tr -d ' ')

SIGNIFICANT=false
REASON=""

# Large commit (5+ files in one commit)
if [ "$NEW_FILES" -ge 5 ]; then
  SIGNIFICANT=true
  REASON="Large commit ($NEW_FILES files changed)"
fi

# New directory structure (3+ dirs)
if [ "$NEW_DIRS" -ge 3 ]; then
  SIGNIFICANT=true
  REASON="${REASON:+$REASON, }New directory structure ($NEW_DIRS dirs)"
fi

if [ "$SIGNIFICANT" = true ]; then
  echo "==============================================================================="
  echo "                    SIGNIFICANT COMMIT DETECTED"
  echo "==============================================================================="
  echo ""
  echo "Reason: $REASON"
  echo ""
  echo "Consider updating CLAUDE.md if project structure or conventions changed."
  echo ""
fi
