# Project Governance Template

Bulletproof governance for Claude Code agentic development.
Prevents stubs, feature creep, scope drift, and unverified completions
through **mechanical enforcement** — not advisory rules.

## Quick Start

### New project
```bash
git clone https://github.com/YOUR_USER/project-governance my-project
cd my-project
./init.sh
```

### Existing project
```bash
cd /path/to/your/project
curl -sL https://raw.githubusercontent.com/YOUR_USER/project-governance/main/init.sh | bash
```

Or copy manually:
```bash
cp -r /path/to/project-governance/{.claude,docs/policies,scripts/verify-all.sh,sprint.yaml.template,backlog.md} /path/to/your/project/
```

## What It Does

### Enforcement Chain

```
Your request
  │
  ├─ SessionStart → injects sprint scope + policy reminder + research status
  │
  ├─ If new feature → /change-request (formal impact analysis)
  │   └─ Approved → sprint.yaml updated with scope + tests
  │   └─ Deferred → backlog.md for next session
  │
  ├─ Before planning:
  │   ├─ research-gate.sh  → research must cite real sources
  │   └─ plan-gate.sh      → architecture requires research evidence
  │
  ├─ During implementation:
  │   ├─ block-deferred.sh → BLOCKS incomplete/deferred code
  │   ├─ protect-files.sh  → BLOCKS edits to protected files
  │   ├─ scope-guard.sh    → BLOCKS edits outside current task
  │   ├─ plan-gate.sh      → BLOCKS "for now" / "temporary" patterns
  │   └─ syntax-check      → validates syntax after every edit
  │
  ├─ Architecture guardian agent:
  │   ├─ Catches assumptions being acted on without verification
  │   ├─ Surfaces "did you check if X already exists?" questions
  │   └─ Blocks design decisions without research evidence
  │
  ├─ When Claude claims "done":
  │   └─ verify-on-stop.sh → compilation, deferred-code scan, types check
  │
  └─ On commit:
      └─ pre-commit hook   → full verification pass
```

### The 6-Phase Build Process

1. **Interview** — Claude captures all requirements via /interview
2. **Architecture** — Spec every component and contract before code
3. **Scope Lock** — sprint.yaml locked, feature freeze begins
4. **Test Scaffolding** — Write failing tests that define "done"
5. **Implementation** — One task at a time, verified, committed
6. **Verification** — Every feature pass/fail, full E2E test

### 10 Architectural Policies

| # | Policy | Hook |
|---|--------|------|
| 1 | No direct DB changes without migration | Architecture guardian |
| 2 | No deferred/incomplete code | block-deferred.sh |
| 3 | No out-of-scope file edits | scope-guard.sh |
| 4 | No API changes without frontend update | Architecture guardian |
| 5 | No feature work during bug fixes | Architecture guardian |
| 6 | Protected files are immutable | protect-files.sh |
| 7 | One task at a time | Process enforcement |
| 8 | No dependency changes without impact analysis | Architecture guardian |
| 9 | Assumptions are questions, not actions | Architecture guardian |
| 10 | Research before architecture, architecture before code | plan-gate.sh + research-gate.sh |

All policies can be overridden with explicit ceremony (logged to decisions_log.md).

### The Three Gates

Every non-trivial implementation passes through three gates IN ORDER:

1. **Research** → `docs/research/[feature].md` — verify every assumption with evidence
2. **Architecture** → `docs/plans/[feature].md` — design citing research, not training data
3. **Implementation** → follow the architecture, deviations update architecture first

Hooks enforce this: you cannot create architecture docs without research docs,
and sprint tasks require research references.

## Customization

After cloning, customize these files:

| File | What to change |
|------|---------------|
| `CLAUDE.md` | Your build commands, style rules, project-specific rules |
| `.claude/hooks/protect-files.sh` | Which files are protected in YOUR project |
| `docs/policies/ARCHITECTURE_POLICY.md` | Add project-specific policies |
| `sprint.yaml` | Define your actual work (copy from template) |

## Skills

| Command | What it does |
|---------|-------------|
| `/interview` | Requirements capture interview |
| `/change-request` | Formal scope expansion with impact analysis |
| `/new-subproject` | Plan non-trivial work as proper sub-project |
| `/verify-system` | Run full verification suite |

## File Structure

```
.claude/
  settings.json              # Hooks + permissions
  hooks/
    block-stubs.sh           # Policy 2: no deferred code
    protect-files.sh         # Policy 6: protected files
    scope-guard.sh           # Policy 3: scoped edits only
    plan-gate.sh             # Policy 10: research before architecture
    research-gate.sh         # Policy 10: research must cite sources
    verify-on-stop.sh        # Verification gate
  agents/
    architecture-guardian.md  # Request evaluator + assumption detector
    verifier.md              # System verification agent
  skills/
    interview/SKILL.md       # Requirements interview
    change-request/SKILL.md  # Scope expansion process
    new-subproject/SKILL.md  # Sub-project planning
    verify-system/SKILL.md   # Verification workflow
docs/
  policies/
    ARCHITECTURE_POLICY.md   # 10 enforced policies
    PLANNING_POLICY.md       # Research-first enforcement
  research/                  # Gate 1: evidence documents
  plans/                     # Gate 2: architecture documents
  subprojects/               # Sub-project plans
  change-requests/           # Change request docs
  features.md                # Feature pass/fail tracking
scripts/
  verify-all.sh              # Master verification
state/
  project_state.json         # Current state
  decisions_log.md           # Decision record
sprint.yaml.template         # Sprint template
backlog.md                   # Deferred work
CLAUDE.md                    # Project rules (customize this)
```

## License

MIT — use freely on any project.
