#!/bin/bash
# POLICY 3 ENFORCEMENT: Only edit files listed in current sprint task scope.
# PreToolUse hook for Edit|Write.
#
# Reads sprint.yaml to determine allowed files for the in_progress task.
# If no sprint.yaml or no active task, allows all edits (planning phase).

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

REPO_ROOT=$(echo "$INPUT" | jq -r '.cwd // "."')
SPRINT_FILE="$REPO_ROOT/sprint.yaml"

# No sprint file = planning phase — allow everything
if [ ! -f "$SPRINT_FILE" ]; then
  exit 0
fi

ALLOWED=$(python3 -c "
import yaml, json, sys
try:
    with open('$SPRINT_FILE') as f:
        sprint = yaml.safe_load(f)
    for task in sprint.get('tasks', []):
        if task.get('status') == 'in_progress':
            files = task.get('files', [])
            # Always allow governance files
            files.extend(['tests/', 'docs/', 'state/', 'backlog.md', 'sprint.yaml', '.claude/'])
            print(json.dumps(files))
            sys.exit(0)
    # No in_progress task — allow all
    print('[]')
except Exception:
    print('[]')
" 2>/dev/null)

if [ "$ALLOWED" = "[]" ] || [ -z "$ALLOWED" ]; then
  exit 0
fi

python3 -c "
import json, sys, os
allowed = json.loads('$ALLOWED')
target = '$FILE_PATH'
target_rel = os.path.relpath(target, '$REPO_ROOT') if os.path.isabs(target) else target

for pattern in allowed:
    if pattern in target_rel or target_rel.startswith(pattern) or target_rel.endswith(pattern):
        sys.exit(0)

print(f'''POLICY 3 VIOLATION: Out-of-scope file edit.

File: {target_rel}
Allowed: {', '.join(allowed[:5])}{'...' if len(allowed) > 5 else ''}

WHY: Unplanned edits have no tests and no verification.

To expand scope: Use /change-request
To fix later: Add to backlog.md
''', file=sys.stderr)
sys.exit(2)
" 2>&1
exit $?
