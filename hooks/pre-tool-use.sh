#!/bin/bash
# PreToolUse — warn before writing async/network code into View files

INPUT=$(cat)

FILE=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('file_path', ''))
except:
    print('')
" 2>/dev/null)

CONTENT=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    ti = d.get('tool_input', {})
    print(ti.get('new_string', ti.get('content', '')))
except:
    print('')
" 2>/dev/null)

BASENAME=$(basename "$FILE" .swift)

# Only care about View/Screen files
if [[ "$BASENAME" != *View* && "$BASENAME" != *Screen* ]]; then
    exit 0
fi

[[ "$FILE" != *.swift ]] && exit 0

VIOLATION=""

if echo "$CONTENT" | grep -qE "\bawait\b|\bURLSession\b|\basync\b"; then
    VIOLATION="async/network code"
fi

if echo "$CONTENT" | grep -qE "\.onAppear\s*\{\s*await|Task\s*\{"; then
    VIOLATION="Task{} or .onAppear { await } in View"
fi

[[ -z "$VIOLATION" ]] && exit 0

echo "[swift-clean-code] MVVM WARNING in $BASENAME.swift:"
echo "  Detected: $VIOLATION"
echo "  Views must not own async work. Move to ViewModel:"
echo "    .onAppear { viewModel.load() }   // ViewModel fires Task internally"
