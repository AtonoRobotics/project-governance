#!/bin/bash
# VERIFICATION GATE: Runs when Claude is about to stop.
# Blocks completion if modified files have syntax errors or prohibited patterns.

INPUT=$(cat)

# Prevent infinite loop on re-run
STOP_HOOK_ACTIVE=$(echo "$INPUT" | jq -r '.stop_hook_active // false')
if [ "$STOP_HOOK_ACTIVE" = "true" ]; then
  exit 0
fi

REPO_ROOT=$(echo "$INPUT" | jq -r '.cwd // "."')
cd "$REPO_ROOT" 2>/dev/null || exit 0

ERRORS=""

# Check modified Python files for syntax
for f in $(git diff --name-only HEAD 2>/dev/null | grep '\.py$'); do
  if [ -f "$f" ]; then
    if ! python3 -c "import ast; ast.parse(open('$f').read())" 2>/dev/null; then
      ERRORS="${ERRORS}\nSyntax error: $f"
    fi
  fi
done

# Check modified files for prohibited patterns
for f in $(git diff --name-only HEAD 2>/dev/null | grep -E '\.(py|tsx?|jsx?)$'); do
  if [ -f "$f" ]; then
    case "$f" in *test*|*verify*|*check*|*hooks/*) continue ;; esac
    STUBS=$(grep -Pin 'implemented.*false|future.scope|not.yet.implemented' "$f" 2>/dev/null | head -3)
    if [ -n "$STUBS" ]; then
      ERRORS="${ERRORS}\nProhibited pattern in $f: $STUBS"
    fi
  fi
done

if [ -n "$ERRORS" ]; then
  echo "{\"decision\": \"block\", \"reason\": \"Verification failed:$ERRORS\"}"
  exit 0
fi

exit 0
