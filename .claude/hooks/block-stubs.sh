#!/bin/bash
# POLICY 2 ENFORCEMENT: No stubs, placeholders, or deferred code.
# PreToolUse hook for Edit|Write — blocks prohibited patterns in code files.

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
NEW_CONTENT=$(echo "$INPUT" | jq -r '.tool_input.content // .tool_input.new_string // empty')

# Skip non-code files and infrastructure that references these patterns
case "$FILE_PATH" in
  *.md|*.txt|*.yaml|*.yml|*.json|*.toml|*.cfg|*.ini|*.env*|*.csv)
    exit 0
    ;;
  *verify*|*check*|*scan*|*lint*|*hooks/*|*policies/*|*SKILL.md|*test*)
    exit 0
    ;;
esac

PATTERNS=(
  "placeholder"
  "stub"
  "TODO"
  "FIXME"
  "not.implemented"
  "not yet implemented"
  "implemented.*false"
  "future.scope"
  "will be added"
  "coming soon"
  "lorem ipsum"
)

for pattern in "${PATTERNS[@]}"; do
  if echo "$NEW_CONTENT" | grep -Pqi "$pattern"; then
    MATCH=$(echo "$NEW_CONTENT" | grep -Pim1 "$pattern")
    cat >&2 <<EOF
POLICY 2 VIOLATION: No stubs or placeholders allowed.

File: $FILE_PATH
Found: $MATCH

WHY: Deferred work becomes permanent. Implement fully or add to backlog.md.

Override: Say "I understand the risk, override policy 2" to proceed.
EOF
    exit 2
  fi
done

exit 0
