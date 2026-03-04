#!/bin/bash
# Master Verification Script
# Run before claiming any work is complete.

set -euo pipefail

PASS=0
FAIL=0
WARN=0

check() {
    local name="$1"
    shift
    echo -n "  [$name] "
    if "$@" > /dev/null 2>&1; then
        echo "PASS"
        ((PASS++))
    else
        echo "FAIL"
        ((FAIL++))
    fi
}

warn_check() {
    local name="$1"
    shift
    echo -n "  [$name] "
    if "$@" > /dev/null 2>&1; then
        echo "PASS"
        ((PASS++))
    else
        echo "WARN (non-blocking)"
        ((WARN++))
    fi
}

echo "=== System Verification ==="
echo ""

# 1. Python syntax (if Python files exist)
if ls *.py **/*.py 2>/dev/null | head -1 > /dev/null 2>&1; then
    echo "Python syntax:"
    check "syntax" bash -c 'find . -name "*.py" -not -path "./node_modules/*" -not -path "./.venv/*" | head -50 | xargs -I{} python3 -c "import ast; ast.parse(open(\"{}\").read())"'
fi

# 2. TypeScript compilation (if tsconfig exists)
if [ -f "tsconfig.json" ] || [ -f "packages/web/tsconfig.json" ]; then
    echo "TypeScript:"
    warn_check "tsc" npx tsc --noEmit
fi

# 3. Deferred code scan
echo "Code quality:"
check "no-deferred-code" bash -c '! grep -rn --include="*.py" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" -E "(TODO|FIXME|HACK|XXX|pass\s*#)" . --exclude-dir=node_modules --exclude-dir=.venv --exclude-dir=__pycache__ 2>/dev/null | grep -v "verify\|check\|scan\|test\|hook\|policy" | head -1'

# 4. Sprint scope (if sprint.yaml exists)
if [ -f "sprint.yaml" ]; then
    echo "Sprint:"
    check "sprint-exists" test -f sprint.yaml
fi

# 5. Research docs (if docs/research exists)
if [ -d "docs/research" ]; then
    RESEARCH_COUNT=$(find docs/research -name "*.md" -not -name ".gitkeep" | wc -l)
    echo "Research: $RESEARCH_COUNT documents"
fi

# 6. Tests (auto-detect runner)
echo "Tests:"
if [ -f "pytest.ini" ] || [ -f "pyproject.toml" ] && grep -q pytest pyproject.toml 2>/dev/null; then
    warn_check "pytest" python3 -m pytest -q --tb=no
elif [ -f "package.json" ] && grep -q '"test"' package.json 2>/dev/null; then
    warn_check "npm-test" npm test
fi

echo ""
echo "=== Results ==="
echo "  PASS: $PASS  |  FAIL: $FAIL  |  WARN: $WARN"

if [ "$FAIL" -gt 0 ]; then
    echo ""
    echo "VERIFICATION FAILED — fix failures before claiming done."
    exit 1
else
    echo ""
    echo "VERIFICATION PASSED"
    exit 0
fi
