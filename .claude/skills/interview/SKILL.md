---
name: interview
description: Requirements capture interview — Phase 1 of build process
disable-model-invocation: true
---

# Requirements Interview: $ARGUMENTS

Before any planning or code, capture ALL requirements.

## Process

Use AskUserQuestion to interview about:
1. **Core functionality** — What does this system do?
2. **Users** — Who uses it and how?
3. **Integrations** — What external systems connect?
4. **Data** — What gets stored, format, volume?
5. **Constraints** — Performance, security, compliance?
6. **Non-goals** — What is explicitly OUT OF SCOPE?

## Output

Write each requirement to `docs/features.md`:

```yaml
- id: F001
  name: "{feature name}"
  description: "{what it does}"
  acceptance: "{what done looks like}"
  verify: "{command that proves it works}"
  priority: must-have | should-have | nice-to-have
  status: pending
```

## Completion

Ask: "Is this the COMPLETE list? Anything not listed goes to backlog."
Mark features.md as LOCKED after approval.
