#!/bin/bash
# POLICY 6 ENFORCEMENT: Protected files are immutable without approval.
# PreToolUse hook for Edit|Write.
#
# CUSTOMIZE: Edit PROTECTED_PATTERNS below for your project.

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Add patterns for files that should never be edited without explicit approval.
# Examples: safety systems, auth configs, production secrets, migration history.
PROTECTED_PATTERNS=(
  "safety/"
  ".env.production"
  "secrets/"
  # Add your protected patterns here:
  # "config/production.yaml"
  # "infrastructure/"
)

for pattern in "${PROTECTED_PATTERNS[@]}"; do
  if echo "$FILE_PATH" | grep -qi "$pattern"; then
    cat >&2 <<EOF
POLICY 6 VIOLATION: Protected file cannot be modified.

File: $FILE_PATH
Matched pattern: $pattern

This file is protected because changes could cause serious damage.
Override requires explicit human approval in this session.

Override: Say "I understand the risk, override policy 6" to proceed.
This will be logged to state/decisions_log.md.
EOF
    exit 2
  fi
done

exit 0
