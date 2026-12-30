# Shared by the other scripts: where the tools are. Use it with `source`.

# Git clients do not use the PATH of the terminal
export PATH="/opt/homebrew/bin:$PATH"

# GODOT can be set from outside, as CI does
if [[ -z "${GODOT:-}" ]]; then
    if command -v godot > /dev/null; then
        GODOT="godot"
    else
        GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
    fi
fi
command -v "$GODOT" > /dev/null || { echo "❌ Godot not found: run ./scripts/setup.sh first." >&2; exit 1; }
