---
name: verify-system
description: Run full verification before claiming work is complete
disable-model-invocation: true
---

# System Verification

Run ALL verification checks. Do not claim "done" until every check passes.

## Checks

1. `bash scripts/verify-all.sh` — master verification
2. Confirm sprint.yaml current task verify commands pass
3. Confirm no new test failures (regression check)
4. Confirm git diff only shows files in current task scope

## Report

For each check, report PASS or FAIL with details.
If ANY check fails, list what needs fixing.
Do NOT mark any task as complete until all checks pass.
