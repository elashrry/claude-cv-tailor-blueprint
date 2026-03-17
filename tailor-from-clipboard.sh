#!/bin/bash
# tailor-from-clipboard.sh
# Opens a new Terminal window and runs /tailor with the current clipboard contents.
# Assign to a macOS Shortcut (Shortcuts.app > Run Shell Script) and bind a hotkey.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
JD_FILE="$REPO_DIR/.pending-jd.md"

JD=$(pbpaste)
if [ -z "$JD" ]; then
    osascript -e 'display alert "Clipboard is empty — copy a job description first"'
    exit 1
fi

# Write JD to a temp file so it survives the shell boundary without escaping issues
printf '%s' "$JD" > "$JD_FILE"

# Write a self-deleting launcher script that Terminal will execute
LAUNCHER=$(mktemp /tmp/tailor_XXXXXX)
cat > "$LAUNCHER" << EOF
#!/bin/bash
cd '$REPO_DIR'
JD=\$(cat '$JD_FILE')
rm -f '$JD_FILE'
claude "/tailor \$JD"
rm -f '$LAUNCHER'
EOF
chmod +x "$LAUNCHER"

# Open Terminal and run the launcher
osascript \
    -e 'tell application "Terminal" to activate' \
    -e "tell application \"Terminal\" to do script \"$LAUNCHER\""
