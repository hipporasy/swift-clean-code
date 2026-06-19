#!/bin/bash
# Stop hook — end of turn, summarize Swift files edited and top rules to verify

TMPFILE=/tmp/swift-cc-edits.txt

[[ ! -f "$TMPFILE" ]] && exit 0

FILES=$(sort -u "$TMPFILE" 2>/dev/null)
rm -f "$TMPFILE"

[[ -z "$FILES" ]] && exit 0

echo ""
echo "[swift-clean-code] Swift files touched this turn:"
while IFS= read -r f; do
    echo "  • $f.swift"
done <<< "$FILES"
echo ""
echo "  Top checks: FORCE-UNWRAP · ANON-OBJECT · ACCESS · MVVM"
echo "  Run /swift-clean-code review to scan."
