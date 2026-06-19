#!/bin/bash
# UserPromptSubmit — detect Swift code in prompt, remind to apply rules

INPUT=$(cat)

PROMPT=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('prompt', ''))
except:
    print('')
" 2>/dev/null)

# Detect Swift code by common keywords
if echo "$PROMPT" | grep -qE "\b(struct|class|func|var|let|import|protocol|enum|extension|@Observable|@MainActor|SwiftUI|UIKit)\b"; then
    echo "[swift-clean-code] Swift code detected in prompt."
    echo "  Rules 1-14:  NAMING · COMMENT · MVVM · POP · OVER-ENGINEER · ANON-OBJECT · ACCESS · EXTENSION · ASYNC · STRUCTURE · FORCE-UNWRAP · COLOR · HIG · FOLDER · MANAGER"
    echo "  Rules 15-24: DELEGATE · DI · ERROR · L10N · MAGIC · LOGGING · TEST · INIT · STREAM · TYPESTATE"
    echo "  Use /swift-clean-code review to audit, /swift-clean-code fix to correct."
fi
