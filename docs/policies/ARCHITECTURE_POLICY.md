# Architecture Policy — Enforced by Hooks

> These rules are **mechanically enforced**. Hooks block violations.
> Override requires explicit ceremony (see Override Protocol below).

## Why This Exists

A well-intentioned request can break the system in ways that aren't obvious.
These policies protect the project from mistakes — including mistakes made by
humans who don't yet know the architectural implications of their request.

---

## Policy 1: No Direct Database Changes

**Rule:** Never add/remove/rename columns without a migration.
**Why:** Model, migration, DB schema, and API schemas must agree.
Changing one without the others causes silent data corruption.
**Correct:** Update model → generate migration → update API schema → run migration.

## Policy 2: No Stubs or Deferred Code

**Rule:** Every function must be fully implemented. No TODO, FIXME, placeholder.
**Enforced by:** `.claude/hooks/block-stubs.sh`
**Why:** Deferred work becomes permanent. Build fully or add to backlog.md.

## Policy 3: No Out-of-Scope File Edits

**Rule:** Only files listed in current sprint.yaml task may be modified.
**Enforced by:** `.claude/hooks/scope-guard.sh`
**Why:** Unplanned edits have no tests, no verification, no rollback plan.

## Policy 4: No API Changes Without Frontend Update

**Rule:** Backend response shape changes require frontend type updates in same commit.
**Why:** Frontend types break silently — app renders blank instead of crashing.

## Policy 5: No Feature Work During Bug Fixes

**Rule:** Bug fixes are minimal. No refactoring, no features, no "improvements."
**Why:** Mixed commits make it impossible to isolate what fixed the bug.

## Policy 6: Protected Files Are Immutable

**Rule:** Certain files cannot be modified without explicit approval.
**Enforced by:** `.claude/hooks/protect-files.sh`
**Why:** Some files control critical behavior (safety, auth, production config).

## Policy 7: One Task at a Time

**Rule:** Only one sprint.yaml task may be in_progress simultaneously.
**Why:** Multiple in-progress tasks mean interleaved changes with no clean rollback.

## Policy 8: No Dependency Changes Without Impact Analysis

**Rule:** Adding/upgrading packages requires compatibility check first.
**Why:** Version conflicts break builds in ways that take hours to debug.

## Policy 9: Assumptions Are Questions, Not Actions

**Rule:** When Claude encounters an ambiguity or assumption during planning or
implementation, it MUST surface it as a question or suggestion — never silently
act on it.
**Enforced by:** Architecture guardian agent + planning gate
**Why:** LLMs default to "plausible action" when uncertain. This produces systems
that look right but are built on wrong foundations. The cost of asking is zero.
The cost of building on a wrong assumption is a rewrite.

**Examples of this policy in action:**

| Wrong (assumption → action) | Right (assumption → question) |
|---|---|
| "I'll create an IK solver for the robot arm" | "The system needs inverse kinematics — does cuRobo/Isaac Sim/motion software already handle this, or should I build one?" |
| "I'll add Redis for caching" | "This needs caching — is Redis already in the stack? Are there constraints on new dependencies?" |
| "I'll use JWT for auth" | "Authentication is needed — is there an existing auth system? What's the preferred approach?" |
| "I'll create a database migration" | "This data needs persistence — is there an existing schema for this? What's the migration workflow?" |
| "The API should return JSON" | "What format does the consumer expect? Is there an existing API contract?" |

**The rule:** If you're about to write code based on something you haven't
verified in the actual codebase or documentation, STOP and ask first.

**Especially dangerous assumptions:**
- "This component doesn't exist yet" (it might — search first)
- "This library can do X" (check the actual docs, not training data)
- "The standard way to do this is..." (what's standard for THIS project?)
- "We need to build X" (something else in the stack may already do X)
- "This is a new requirement" (it might already be implemented)

## Policy 10: Research Before Architecture, Architecture Before Code

**Rule:** Non-trivial work must pass through three gates: Research → Architecture → Implementation.
**Enforced by:** `.claude/hooks/plan-gate.sh` + `.claude/hooks/research-gate.sh`
**Why:** Wrong architecture costs 10x-100x more to fix than researching the right one.
**Full detail:** See `docs/policies/PLANNING_POLICY.md`

---

## Override Protocol

To override any policy:
1. Claude explains the risk in plain language
2. Human says "I understand the risk, override policy [N]"
3. Override logged to `state/decisions_log.md`
4. Override applies to ONE action only — policy re-engages immediately
