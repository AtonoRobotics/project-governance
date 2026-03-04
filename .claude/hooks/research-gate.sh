#!/bin/bash
# Research Gate — Validates research documents have real evidence
# Triggered on Write/Edit to docs/research/*.md
# Ensures research isn't just hallucinated "evidence"

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // empty')

# Only check research documents
[ -z "$FILE_PATH" ] && exit 0
echo "$FILE_PATH" | grep -q 'docs/research/' || exit 0

CONTENT=$(echo "$INPUT" | jq -r '.tool_input.new_string // .tool_input.content // empty')
[ -z "$CONTENT" ] && exit 0

# === Check: Research must have evidence table ===
if ! echo "$CONTENT" | grep -qE '\|.*\|.*\|'; then
    echo "BLOCKED: Research document has no evidence table." >&2
    echo "Research must include a table of verified assumptions with sources." >&2
    echo "Format: | Assumption | Evidence | Source |" >&2
    exit 2
fi

# === Check: Research must cite actual sources ===
# Look for URLs, file paths, or "docs" references
if ! echo "$CONTENT" | grep -qE '(https?://|docs/|\.md|\.py|\.ts|\.yaml|man page|official doc|changelog|release notes)'; then
    echo "WARNING: Research document contains no source references." >&2
    echo "Evidence should cite: URLs, file paths, documentation pages, or changelogs." >&2
    echo "Unverified assumptions WILL cause architecture failures." >&2
    # Warning only, not blocking — some research is from installed tools/commands
fi

# === Check: Research must acknowledge unknowns ===
if ! echo "$CONTENT" | grep -qiE '(unknown|uncertain|needs? (spike|test|verification|prototype)|not (yet )?verified|to be confirmed)'; then
    echo "NOTE: Research document claims 100% certainty on all assumptions." >&2
    echo "This is suspicious. Real research almost always has unknowns." >&2
    echo "If all assumptions are truly verified, add a note explaining why." >&2
    # Note only, not blocking
fi

exit 0
