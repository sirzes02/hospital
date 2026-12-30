#!/bin/bash
# Formats and checks all our GDScript code. With --check it changes nothing, as in CI.
#   ./scripts/format.sh [--check]
set -euo pipefail
export PATH="/opt/homebrew/bin:$PATH"
cd "$(dirname "$0")/.."

if [[ "${1:-}" == "--check" ]]; then
    gdformat --check src test
else
    gdformat src test
fi
gdlint src test
