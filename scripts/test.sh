#!/bin/bash
# Runs the tests without a window. What goes after it is for GUT:
#   ./scripts/test.sh
#   ./scripts/test.sh -gselect=test_flashlight
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/env.sh

REPORT="build/tests.xml"
mkdir -p build
touch build/.gdignore # Godot does not look inside
rm -f "$REPORT"

# A new class is not known until Godot looks at the project
"$GODOT" --headless --path . --import > build/import.log 2>&1 || { cat build/import.log >&2; exit 1; }

"$GODOT" --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://test -ginclude_subdirs -gexit \
    -gjunit_xml_file="res://$REPORT" "$@" 2>&1 | tee build/tests.log

# Godot can end with 0 although a script did not compile: look at what really happened
if grep -Eq 'SCRIPT ERROR|Parse Error|Failed to load script' build/tests.log; then
    echo "❌ There are script errors above." >&2
    exit 1
fi
grep -Eq '<testcase' "$REPORT" 2> /dev/null || { echo "❌ No test was run." >&2; exit 1; }
