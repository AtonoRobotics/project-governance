# Planning Policy — Research Before Architecture, Architecture Before Code

> **These rules are mechanically enforced.** Violation produces systems that
> _seem_ correct but fail under real conditions.

---

## Why This Exists

LLMs are optimized to produce plausible-sounding output quickly. This creates
a systematic failure mode: **hallucinated architecture** — plans that look
right, compile, maybe even pass basic tests, but are built on assumptions
instead of facts.

Symptoms of hallucinated architecture:
- "Let me create a simple version first" (the simple version becomes permanent)
- Choosing libraries without checking if they exist/are maintained/fit constraints
- Designing APIs without reading the actual docs of systems being integrated
- Assuming data formats, protocols, or behaviors instead of verifying them
- Planning around the LLM's training data instead of the project's actual state
- Optimistic estimates of what's "easy" when the LLM has never run the code

**Right is always faster.** Fixing a wrong architecture costs 10x-100x more
than researching the right one upfront.

---

## The Three Gates

Every non-trivial implementation must pass through three gates IN ORDER.
Skipping a gate is a policy violation.

### Gate 1: Research (Evidence Gathering)

**Rule:** Before designing ANY architecture, gather evidence for every
assumption. No design decision may rest on "I think" or "probably" or
"typically."

**Required evidence for each integration point:**
- [ ] Read the ACTUAL documentation (not training data memory)
- [ ] Check the ACTUAL version installed/available
- [ ] Verify the ACTUAL API signatures and return types
- [ ] Find ACTUAL working examples (from docs, not hallucinated)
- [ ] Confirm compatibility with YOUR stack versions

**Required evidence for each data flow:**
- [ ] What format does the source ACTUALLY produce?
- [ ] What format does the destination ACTUALLY consume?
- [ ] What happens on error/timeout/malformed input ACTUALLY?

**Required evidence for each dependency:**
- [ ] Is this package ACTUALLY maintained? (last release date)
- [ ] Does it ACTUALLY support your runtime? (check version matrix)
- [ ] What is the ACTUAL install size and dependency tree?
- [ ] Are there ACTUAL known issues with your setup?

**Verification:** Research phase produces a `docs/research/[feature].md` with:
```markdown
## Research: [Feature Name]
Date: YYYY-MM-DD

### Assumptions Verified
| Assumption | Evidence | Source |
|------------|----------|--------|
| "Redis supports pub/sub" | Yes, SUBSCRIBE/PUBLISH commands | redis.io/docs/interact/pubsub |
| "fastapi supports websockets" | Yes, WebSocket class in starlette | fastapi.tiangolo.com/advanced/websockets |

### Assumptions INVALIDATED
| Assumption | Reality | Impact |
|------------|---------|--------|
| "Library X supports Python 3.12" | Last release 2022, Python 3.10 max | Must find alternative |

### Unknowns (require spike/prototype)
| Unknown | Proposed spike | Time estimate |
|---------|---------------|---------------|
| "Can cuRobo handle >6 DOF?" | Write test with 7-DOF arm model | 2 hours |
```

### Gate 2: Architecture (Evidence-Based Design)

**Rule:** Architecture MUST reference research evidence. Every design decision
must cite its evidence. "I chose X because [research finding Y]."

**Architecture document must include:**
1. **System context** — what exists, what's being added, how they connect
2. **Component design** — each component with its responsibility and contracts
3. **Data flow** — actual formats verified in Gate 1, not assumed
4. **Error handling** — what actually fails and how (from research, not guessing)
5. **Dependency manifest** — exact versions, verified compatible
6. **Anti-patterns** — what this design intentionally DOES NOT do and why
7. **Verification plan** — how to prove each component works before integration

**Architecture review checklist:**
- [ ] Every external integration cites research evidence
- [ ] No "TODO: research this later" items remain
- [ ] Data formats match what source/destination actually use
- [ ] Error cases are from actual documentation, not imagined
- [ ] Dependencies are pinned to verified-compatible versions
- [ ] No components exist "for future flexibility" (YAGNI)

### Gate 3: Implementation (Following the Architecture)

**Rule:** Implementation follows the architecture document. Deviations during
implementation mean the architecture was wrong — go back to Gate 2, don't
silently diverge.

**During implementation, if you discover:**
- The architecture can't work as designed → STOP. Update architecture. Get approval.
- A "simpler" approach exists → Document it as an alternative in architecture.
  The human decides, not the LLM.
- A dependency doesn't work as researched → STOP. Update research. Cascade to
  architecture. The fix propagates forward, not backward.
- You need to add something not in the architecture → /change-request.

---

## Prohibited Planning Patterns

These are the specific failure modes this policy prevents:

### 1. "Quick prototype first"
**Why it fails:** The prototype becomes the product. Shortcuts taken "temporarily"
become permanent. You cannot incrementally fix a wrong foundation.
**Instead:** Research → Architect → Build right the first time.

### 2. "I'll use [library] for this"
**Why it fails:** The LLM is citing training data, not current reality. The library
may be deprecated, incompatible, or not do what the LLM thinks.
**Instead:** Research the library. Read its actual docs. Check its actual version.

### 3. "This is straightforward"
**Why it fails:** The LLM has never run this code. What seems straightforward from
training data may have edge cases, version incompatibilities, or platform-specific
issues that only surface at runtime.
**Instead:** Treat nothing as straightforward. Verify everything.

### 4. "Similar to how X works"
**Why it fails:** Analogies from other systems are the #1 source of wrong assumptions.
System X may have different constraints, versions, or behaviors than System Y.
**Instead:** Research System Y directly. Don't assume similarity.

### 5. "We can always change it later"
**Why it fails:** Changing foundational decisions later costs 10x-100x more.
Dependencies, tests, and downstream code all calcify around the initial choice.
**Instead:** Get it right now. The time spent researching is always less than
the time spent fixing a wrong foundation.

### 6. "The standard approach is..."
**Why it fails:** There is no universal standard. What's standard depends on your
stack, your constraints, your scale, your team. Generic advice produces generic
(wrong) architectures.
**Instead:** Research what works for YOUR specific situation.

---

## Enforcement

### Hook: plan-gate.sh (PreToolUse on Write|Edit)

When creating files in `docs/plans/` or architecture documents:
- Verify a corresponding `docs/research/[feature].md` exists
- Block if research document is empty or missing evidence table

### Architecture Guardian Agent

The architecture guardian evaluates plans against this policy:
- Flags any design decision without cited research evidence
- Flags any "simple version" or "for now" language
- Flags any dependency not verified in research document
- Requires explicit acknowledgment of unknowns

### Sprint Template

The sprint.yaml template requires a `research_doc` field for each task.
Tasks without research references cannot be started.

---

## Override

Same protocol as ARCHITECTURE_POLICY.md:
1. Claude explains the risk of skipping research/architecture
2. Human says "I understand the risk, override planning policy"
3. Override logged to `state/decisions_log.md`
4. Override applies to ONE action only
