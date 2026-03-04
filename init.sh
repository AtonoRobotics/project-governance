#!/bin/bash
# Project Governance — Bootstrap Script
# Usage: ./init.sh [target-directory]
# If no target, installs into current directory.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-.}"

echo "=== Project Governance Bootstrap ==="
echo "Source: $SCRIPT_DIR"
echo "Target: $(realpath "$TARGET")"
echo ""

# Validate target
if [ ! -d "$TARGET" ]; then
    echo "ERROR: Target directory '$TARGET' does not exist."
    exit 1
fi

# Don't overwrite existing governance
if [ -f "$TARGET/.claude/hooks/block-deferred.sh" ]; then
    echo "WARNING: Governance hooks already exist in $TARGET"
    read -p "Overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted."
        exit 0
    fi
fi

echo "Installing governance files..."

# Create directory structure
mkdir -p "$TARGET/.claude/hooks"
mkdir -p "$TARGET/.claude/agents"
mkdir -p "$TARGET/.claude/skills/interview"
mkdir -p "$TARGET/.claude/skills/change-request"
mkdir -p "$TARGET/.claude/skills/new-subproject"
mkdir -p "$TARGET/.claude/skills/verify-system"
mkdir -p "$TARGET/docs/policies"
mkdir -p "$TARGET/docs/research"
mkdir -p "$TARGET/docs/plans"
mkdir -p "$TARGET/docs/subprojects"
mkdir -p "$TARGET/docs/change-requests"
mkdir -p "$TARGET/scripts"
mkdir -p "$TARGET/state"

# Copy hooks
cp "$SCRIPT_DIR/.claude/hooks/"*.sh "$TARGET/.claude/hooks/"
chmod +x "$TARGET/.claude/hooks/"*.sh

# Copy agents
cp "$SCRIPT_DIR/.claude/agents/"*.md "$TARGET/.claude/agents/"

# Copy skills
for skill in interview change-request new-subproject verify-system; do
    cp "$SCRIPT_DIR/.claude/skills/$skill/SKILL.md" "$TARGET/.claude/skills/$skill/SKILL.md"
done

# Copy settings (merge if exists)
if [ -f "$TARGET/.claude/settings.json" ]; then
    echo "NOTE: .claude/settings.json already exists."
    echo "Saving governance settings as .claude/settings.governance.json"
    echo "You must manually merge the hooks into your settings.json."
    cp "$SCRIPT_DIR/.claude/settings.json" "$TARGET/.claude/settings.governance.json"
else
    cp "$SCRIPT_DIR/.claude/settings.json" "$TARGET/.claude/settings.json"
fi

# Copy policies
cp "$SCRIPT_DIR/docs/policies/"*.md "$TARGET/docs/policies/"

# Copy templates (don't overwrite if they exist)
for file in sprint.yaml.template backlog.md; do
    if [ ! -f "$TARGET/$file" ]; then
        cp "$SCRIPT_DIR/$file" "$TARGET/$file"
    else
        echo "SKIP: $TARGET/$file already exists"
    fi
done

# Copy state templates (don't overwrite)
for file in project_state.json decisions_log.md; do
    if [ ! -f "$TARGET/state/$file" ]; then
        cp "$SCRIPT_DIR/state/$file" "$TARGET/state/$file"
    else
        echo "SKIP: $TARGET/state/$file already exists"
    fi
done

# Copy features template
if [ ! -f "$TARGET/docs/features.md" ]; then
    cp "$SCRIPT_DIR/docs/features.md" "$TARGET/docs/features.md"
fi

# Copy verification script
cp "$SCRIPT_DIR/scripts/verify-all.sh" "$TARGET/scripts/verify-all.sh" 2>/dev/null || true
chmod +x "$TARGET/scripts/verify-all.sh" 2>/dev/null || true

# Copy CLAUDE.md only if none exists
if [ ! -f "$TARGET/CLAUDE.md" ]; then
    cp "$SCRIPT_DIR/CLAUDE.md" "$TARGET/CLAUDE.md"
    echo "NOTE: Created CLAUDE.md — customize build commands and style rules."
else
    echo "SKIP: CLAUDE.md already exists. Review docs/policies/ for governance rules."
fi

# Gitkeep empty directories
for dir in docs/research docs/plans docs/subprojects docs/change-requests; do
    touch "$TARGET/$dir/.gitkeep"
done

echo ""
echo "=== Governance Installed ==="
echo ""
echo "Next steps:"
echo "  1. Edit CLAUDE.md — add your build/test/typecheck commands"
echo "  2. Edit .claude/hooks/protect-files.sh — add YOUR protected file patterns"
echo "  3. Copy sprint.yaml.template to sprint.yaml and define your tasks"
echo "  4. Run /interview to capture requirements into docs/features.md"
echo ""
echo "Enforcement chain:"
echo "  6 hooks active (deferred-code, protected-files, scope, plan-gate, research, verify)"
echo ""
echo "The Three Gates: RESEARCH -> ARCHITECTURE -> IMPLEMENTATION"
echo "Right is always faster."
