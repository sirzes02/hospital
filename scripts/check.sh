#!/bin/bash
# Everything CI checks: format, lint and tests.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -d src || ! -d test || ! -d addons/gut ]]; then
    echo "Nothing to check yet: it needs src/, test/ and addons/gut."
    exit 0
fi

./scripts/format.sh --check
./scripts/test.sh
