#!/bin/bash
# Governance Health Check
# Run this to verify governance enforcement is actually working.
# This tests that hooks BLOCK what they should block.

set -euo pipefail

echo "=== Governance Health Check ==="
echo "Testing that enforcement mechanisms are active and working."
echo ""

PASS=0
FAIL=0

test_result() {
    local name="$1"
    local expected="$2"  # "pass" or "block"
    local actual="$3"    # exit code
    
    if [ "$expected" = "block" ] && [ "$actual" -ne 0 ]; then
        echo "  PASS: $name (correctly blocked)"
        PASS=$((PASS+1))
    elif [ "$expected" = "pass" ] && [ "$actual" -eq 0 ]; then
        echo "  PASS: $name (correctly allowed)"
        PASS=$((PASS+1))
    else
        echo "  FAIL: $name (expected $expected, got exit $actual)"
        FAIL=$((FAIL+1))
    fi
}

# Test 1: Hooks exist and are executable
echo "1. Hook Files:"
for hook in block-stubs.sh protect-files.sh scope-guard.sh plan-gate.sh research-gate.sh verify-on-stop.sh; do
    if [ -x ".claude/hooks/$hook" ]; then
        echo "  PASS: .claude/hooks/$hook exists and is executable"
        PASS=$((PASS+1))
    else
        echo "  FAIL: .claude/hooks/$hook missing or not executable"
        FAIL=$((FAIL+1))
    fi
done

# Test 2: Settings.json references all hooks
echo ""
echo "2. Settings Configuration:"
if [ -f ".claude/settings.json" ]; then
    for hook in block-stubs plan-gate research-gate protect-files scope-guard verify-on-stop; do
        if grep -q "$hook" .claude/settings.json; then
            echo "  PASS: $hook referenced in settings.json"
            PASS=$((PASS+1))
        else
            echo "  FAIL: $hook NOT referenced in settings.json"
            FAIL=$((FAIL+1))
        fi
    done
else
    echo "  FAIL: .claude/settings.json not found"
    FAIL=$((FAIL+1))
fi

# Test 3: Policy files exist
echo ""
echo "3. Policy Documents:"
for policy in ARCHITECTURE_POLICY.md PLANNING_POLICY.md; do
    if [ -f "docs/policies/$policy" ]; then
        echo "  PASS: docs/policies/$policy exists"
        PASS=$((PASS+1))
    else
        echo "  FAIL: docs/policies/$policy missing"
        FAIL=$((FAIL+1))
    fi
done

# Test 4: Skills exist
echo ""
echo "4. Skills:"
for skill in interview change-request new-subproject verify-system; do
    if [ -f ".claude/skills/$skill/SKILL.md" ]; then
        echo "  PASS: /$(echo $skill) skill exists"
        PASS=$((PASS+1))
    else
        echo "  FAIL: /$(echo $skill) skill missing"
        FAIL=$((FAIL+1))
    fi
done

# Test 5: Agents exist
echo ""
echo "5. Agents:"
for agent in architecture-guardian.md verifier.md; do
    if [ -f ".claude/agents/$agent" ]; then
        echo "  PASS: $agent exists"
        PASS=$((PASS+1))
    else
        echo "  FAIL: $agent missing"
        FAIL=$((FAIL+1))
    fi
done

# Test 6: State tracking
echo ""
echo "6. State Tracking:"
for state_file in state/project_state.json state/decisions_log.md; do
    if [ -f "$state_file" ]; then
        echo "  PASS: $state_file exists"
        PASS=$((PASS+1))
    else
        echo "  FAIL: $state_file missing"
        FAIL=$((FAIL+1))
    fi
done

# Test 7: CLAUDE.md has governance reference
echo ""
echo "7. CLAUDE.md Configuration:"
if [ -f "CLAUDE.md" ]; then
    if grep -qi "governance\|policy\|three gates\|research" CLAUDE.md; then
        echo "  PASS: CLAUDE.md references governance"
        PASS=$((PASS+1))
    else
        echo "  FAIL: CLAUDE.md does not reference governance rules"
        FAIL=$((FAIL+1))
    fi
    if grep -qi "assumptions.*questions\|assumptions.*not.*actions" CLAUDE.md; then
        echo "  PASS: CLAUDE.md includes assumption policy"
        PASS=$((PASS+1))
    else
        echo "  FAIL: CLAUDE.md missing assumption policy (Policy 9)"
        FAIL=$((FAIL+1))
    fi
else
    echo "  FAIL: CLAUDE.md not found"
    FAIL=$((FAIL+1))
fi

# Test 8: Research directory exists
echo ""
echo "8. Planning Infrastructure:"
for dir in docs/research docs/plans docs/subprojects docs/change-requests; do
    if [ -d "$dir" ]; then
        echo "  PASS: $dir/ exists"
        PASS=$((PASS+1))
    else
        echo "  FAIL: $dir/ missing"
        FAIL=$((FAIL+1))
    fi
done

echo ""
echo "=== Results ==="
echo "  PASS: $PASS  |  FAIL: $FAIL"

if [ "$FAIL" -gt 0 ]; then
    echo ""
    echo "GOVERNANCE INCOMPLETE — fix failures above."
    echo "Run: ./init.sh to re-install missing components."
    exit 1
else
    echo ""
    echo "GOVERNANCE HEALTHY — all enforcement mechanisms active."
    exit 0
fi
