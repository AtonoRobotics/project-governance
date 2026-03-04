---
name: new-subproject
description: Plan any non-trivial work as a proper sub-project before implementation
disable-model-invocation: true
---

# Sub-Project Planning: $ARGUMENTS

Every non-trivial request MUST go through this planning process.
No code is written until the plan is approved.

## Step 1: Requirements Capture

Interview the human using AskUserQuestion:
- What exactly should this do?
- What does "done" look like?
- What should it NOT do? (explicit non-goals)
- Are there constraints (performance, compatibility, security)?

Write answers to `docs/subprojects/SP-{number}-{slug}.md`.

## Step 2: Architecture Analysis

Research the codebase to answer:
- Which existing files does this touch?
- Which existing features could it break?
- What new files need to be created?
- What DB changes are needed (if any)?
- What API changes are needed (if any)?
- What frontend changes are needed (if any)?

Document in the sub-project file under "## Architecture Analysis".

## Step 3: Dependency Map

```markdown
## Dependency Map

### Must exist before this work:
- {list prerequisites}

### This work enables:
- {list what depends on this}

### Files modified (complete list):
- {every file, no surprises during implementation}

### Files created:
- {every new file}
```

## Step 4: Acceptance Criteria

```markdown
## Acceptance Criteria

Each criterion has a verify command that MUST pass.

1. {criterion} → `verify command`
2. {criterion} → `verify command`
3. {criterion} → `verify command`

## Regression Checks

These existing tests must STILL pass after implementation:
- `python3 -m pytest tests/ -q` → all pass
- `cd packages/web && npx tsc --noEmit` → clean
- `python3 scripts/check_spec_drift.py` → no drift
```

## Step 5: Task Breakdown

```markdown
## Tasks (implementation order)

- T1: {task} — files: [{list}] — verify: `{command}`
- T2: {task} — files: [{list}] — verify: `{command}` — depends: T1
- T3: {task} — files: [{list}] — verify: `{command}` — depends: T1, T2
```

## Step 6: Test-First Scaffolding

```markdown
## Tests to Write Before Implementation

- `tests/test_{feature}.py::test_{criterion_1}`
- `tests/test_{feature}.py::test_{criterion_2}`

These tests MUST FAIL before implementation (proves they test real behavior).
```

## Step 7: Present Plan for Approval

Use AskUserQuestion:

"Here is the complete sub-project plan for {name}:
- {N} tasks across {M} files
- {K} acceptance criteria with verify commands
- Estimated context: {low/medium/high}
- Risk areas: {list}

Options:"
- "Approve and begin implementation"
- "Modify the plan"
- "Defer to backlog"
- "Cancel"

## Step 8: If Approved

1. Generate sprint.yaml entries for each task
2. Write the failing test scaffolding
3. Commit the plan + tests (before any implementation)
4. Begin implementation one task at a time
5. Each task: implement → verify → regression check → commit
6. After all tasks: run ALL acceptance criteria
7. Mark sub-project complete

## Step 9: If Deferred

1. Save the complete plan to `docs/subprojects/SP-{number}-{slug}.md`
2. Add summary to `backlog.md`
3. Return to current work
