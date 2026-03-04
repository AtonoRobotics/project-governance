# Project Rules

## GOVERNANCE
- Read `docs/policies/ARCHITECTURE_POLICY.md` — 10 enforced policies
- Read `docs/policies/PLANNING_POLICY.md` — research-first enforcement

## The Three Gates — MANDATORY

**You MUST pass through these gates IN ORDER. No exceptions. No shortcuts.**

1. **RESEARCH** — Gather evidence. Read actual docs. Verify actual versions.
   Every assumption must have a source. Output: `docs/research/[feature].md`
2. **ARCHITECTURE** — Design citing research evidence. Every decision references
   a verified fact. Output: `docs/plans/[feature].md`
3. **IMPLEMENTATION** — Follow the architecture. Deviations → update architecture
   first, don't silently diverge.

**Skipping gates is a policy violation enforced by hooks.**

## ASSUMPTIONS ARE QUESTIONS — Policy 9

**If you are uncertain about ANYTHING, ASK. Never silently act on an assumption.**

Before writing ANY code, ask yourself: "Am I assuming something exists or doesn't exist?"
- "I'll build X" → SEARCH FIRST. X may already exist in the stack.
- "I'll use [library]" → CHECK FIRST. Read the actual docs for the actual version.
- "This needs [component]" → VERIFY FIRST. The stack may already provide it.
- "The standard approach is..." → WRONG QUESTION. What does THIS project need?

**Assumptions become questions or suggestions, never actions.**

## Prohibited Patterns
- "Let me create a simple version first" → NO. Build the right version.
- "I'll use [library]" without checking docs → NO. Research first.
- "This is straightforward" → NO. Verify everything.
- "Similar to how X works" → NO. Research Y directly.
- "We can always change it later" → NO. Get it right now.
- "The standard approach is..." → NO. What works for THIS project?
- "For now" / "temporary" / "quick fix" → NO. Correct or defer.
- "I'll create an X for this" → STOP. Does X already exist? Search first.

## Build commands
- Backend: `# ADD YOUR BUILD COMMAND HERE`
- Frontend: `# ADD YOUR BUILD COMMAND HERE`
- Test: `# ADD YOUR TEST COMMAND HERE`
- Type check: `# ADD YOUR TYPE CHECK COMMAND HERE`

## Verification (MUST run before claiming done)
- `bash scripts/verify-all.sh`

## Non-negotiable
- No stubs, placeholders, TODO, FIXME, or deferred work in code
- No file edits outside current sprint.yaml task scope
- No feature additions without /change-request or /new-subproject
- No dependency changes without impact analysis
- Every task verified before commit
- Research evidence required before architecture
- Architecture required before implementation

## Workflow
1. Read sprint.yaml for current scope
2. One task at a time — complete and commit before starting next
3. Research phase: verify every assumption with evidence
4. Architecture phase: design citing research evidence
5. Write failing test BEFORE implementation
6. Implement following the architecture (no silent deviations)
7. Run verify-all.sh before claiming done
8. New requests during implementation → /change-request

## Style
- # ADD YOUR CODE STYLE RULES HERE
