#!/bin/bash
# Prepares a fresh clone for development: tools, git hooks and a first check.
#   ./scripts/setup.sh
# Safe to run again at any time: every step skips what is already done.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { echo ""; echo "▶ $1"; }

step "Tools (Brewfile)"
if ! command -v brew > /dev/null; then
    echo "❌ Homebrew not found: install it from https://brew.sh and run this script again." >&2
    exit 1
fi
brew bundle install --file=Brewfile --no-upgrade

step "Git hooks"
git config core.hooksPath scripts/hooks
echo "commit-msg checks Conventional Commits, and pre-commit the format."

step "Format, lint and tests"
./scripts/check.sh

echo ""
echo "✅ Ready. Open the project with Godot, and see docs/ROADMAP.md for what comes next."
