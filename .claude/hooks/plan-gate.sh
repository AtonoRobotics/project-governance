#!/bin/bash
# Plan Gate — Enforces PLANNING_POLICY.md
# Blocks architecture/plan documents that lack research evidence.
# Blocks implementation of tasks that have no research doc.

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // empty')

# Skip if not a file write
[ -z "$FILE_PATH" ] && exit 0

# === Check 1: Architecture docs must have research backing ===
# If writing to docs/plans/ or docs/architecture/, verify research exists
if echo "$FILE_PATH" | grep -qE 'docs/(plans|architecture)/'; then
    FEATURE_NAME=$(basename "$FILE_PATH" | sed 's/\.[^.]*$//')
    RESEARCH_DIR="docs/research"

    if [ ! -d "$RESEARCH_DIR" ]; then
        echo "BLOCKED: No research directory found." >&2
        echo "Planning Policy requires docs/research/$FEATURE_NAME.md before creating architecture." >&2
        echo "Run research phase first: gather evidence for every assumption." >&2
        exit 2
    fi

    RESEARCH_FILE="$RESEARCH_DIR/$FEATURE_NAME.md"
    if [ ! -f "$RESEARCH_FILE" ]; then
        echo "BLOCKED: No research document found at $RESEARCH_FILE" >&2
        echo "Planning Policy requires research evidence before architecture." >&2
        echo "Create $RESEARCH_FILE with verified assumptions, evidence sources, and invalidated assumptions." >&2
        exit 2
    fi

    # Check research file has actual content (not just template)
    if [ "$(wc -l < "$RESEARCH_FILE")" -lt 10 ]; then
        echo "BLOCKED: Research document $RESEARCH_FILE appears incomplete (< 10 lines)." >&2
        echo "Research must include: Assumptions Verified table, evidence sources, and any invalidated assumptions." >&2
        exit 2
    fi
fi

# === Check 2: Code files for unresearched claims ===
# Scan new content for hallucination markers
CONTENT=$(echo "$INPUT" | jq -r '.tool_input.new_string // .tool_input.content // empty')

if [ -n "$CONTENT" ]; then
    # Check for "for now", "simple version", "we can change later" in code comments
    if echo "$CONTENT" | grep -qiE '(for now|simple version|change (this |it )?later|placeholder|quick (and dirty|hack|fix)|temporary solution|TODO.*later|HACK|good enough)'; then
        MATCH=$(echo "$CONTENT" | grep -iE '(for now|simple version|change (this |it )?later|placeholder|quick (and dirty|hack|fix)|temporary solution|TODO.*later|HACK|good enough)' | head -1)
        echo "BLOCKED: Detected shortcut language in code: '$MATCH'" >&2
        echo "Planning Policy prohibits 'for now' implementations." >&2
        echo "Either implement correctly or defer to backlog.md via /change-request." >&2
        exit 2
    fi
fi

exit 0
