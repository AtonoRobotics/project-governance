---
name: change-request
description: Formal scope expansion process — required for any new work not in sprint.yaml
disable-model-invocation: true
---

# Change Request Process

A scope expansion has been requested: $ARGUMENTS

## This is a formal change process. Follow every step.

### Step 1: Document the Request

Create or append to `docs/change-requests/CR-{next_number}.md`:

```markdown
# CR-{number}: {title}

**Requested:** {date}
**Requestor:** Human operator
**Status:** PENDING REVIEW

## Description
{what was requested}

## Current Sprint Impact
- Tasks remaining: {count from sprint.yaml}
- Context used: {estimate}
```

### Step 2: Impact Analysis

Research and document:

```markdown
## Impact Analysis

### Files Affected
{list every file that would need to change}

### Dependencies
{what existing features does this touch?}

### Risk Assessment
- Will this break existing tests? {yes/no + which ones}
- Does this change any API contract? {yes/no + which endpoints}
- Does this change the DB schema? {yes/no + migration needed?}
- Does this touch safety-critical code? {yes/no}
- Estimated context cost: {low/medium/high}

### Regression Risk
{what could break that currently works}
```

### Step 3: Alternatives

```markdown
## Alternatives Considered
1. **Do it now** — Risk: {risk level}. Cost: {context/time}.
2. **Add to backlog** — Build in dedicated session with proper tests.
3. **Partial implementation** — NOT ALLOWED (policy 2).
4. **Different approach** — {if there's a simpler way to achieve the goal}

## Recommendation
{which alternative and why}
```

### Step 4: Present to Human

Use AskUserQuestion to present the change request with these options:
- "Approve: Add to current sprint" — sprint.yaml updated, tests added first
- "Defer: Add to backlog" — logged in backlog.md for next session
- "Modify: Change the request" — revise and re-analyze
- "Cancel: Don't do this"

### Step 5: If Approved

1. Update sprint.yaml with the new task (including file scope and verify commands)
2. Write failing tests for the new feature BEFORE implementation
3. Log the approval in state/decisions_log.md:
   ```
   ## CR-{number}: {title}
   **Decision:** Approved for current sprint
   **Risk accepted:** {from impact analysis}
   **Date:** {date}
   ```
4. Proceed with implementation following normal task flow

### Step 6: If Deferred

1. Add to backlog.md with the full impact analysis
2. Log in state/decisions_log.md:
   ```
   ## CR-{number}: {title}
   **Decision:** Deferred to backlog
   **Reason:** {why}
   **Date:** {date}
   ```
3. Return to current sprint work
