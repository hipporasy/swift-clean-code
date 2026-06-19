#!/bin/bash
# PostToolUse — detects Swift file edits, suggests relevant rules, tracks for Stop hook

INPUT=$(cat)
FILE=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('file_path', ''))
except:
    print('')
" 2>/dev/null)

[[ "$FILE" != *.swift ]] && exit 0

BASENAME=$(basename "$FILE" .swift)

# Track edited files for Stop hook
echo "$BASENAME" >> /tmp/swift-cc-edits.txt

echo "[swift-clean-code] $BASENAME.swift —"

if [[ "$BASENAME" == *ViewModel* || "$BASENAME" == *Store* ]]; then
    echo "  MVVM: @Observable @MainActor, State struct, no async direct in View"
    echo "  ACCESS: private(set) on state, private on internal methods"

elif [[ "$BASENAME" == *View* || "$BASENAME" == *Screen* ]]; then
    echo "  MVVM: no business logic in body, no Task{} here, .onAppear → viewModel.load()"
    echo "  POP: no @StateObject, use @State var viewModel = ViewModel()"
    echo "  COLOR: no Color(red:green:blue:) or Color.white — use semantic or named asset"
    echo "  HIG: tap targets ≥44pt, .font(.title/.body) not .system(size:), sheet needs dismiss"

elif [[ "$BASENAME" == *Service* || "$BASENAME" == *Dispatcher* ]]; then
    echo "  ANON-OBJECT: no inline JSONEncoder()/JSONDecoder() — use .shared"
    echo "  ASYNC: async throws, no try? on critical paths"
    echo "  FORCE-UNWRAP: no try! on encode/decode"
    echo "  NAMING: Service = network only — local/disk storage → use Persistence suffix"

elif [[ "$BASENAME" == *Api* || "$BASENAME" == *Request* ]]; then
    echo "  FORCE-UNWRAP: no try! JSONEncoder().encode() — propagate with try"
    echo "  EXTENSION: no business logic on foreign types (Dictionary, URL, etc.)"
    echo "  ACCESS: final class on concrete leaf types"

elif [[ "$BASENAME" == *Repository* ]]; then
    echo "  ANON-OBJECT: no inline JSONDecoder() — inject or use .shared"
    echo "  ASYNC: async throws, handle errors at boundary"
    echo "  ERROR: typed enum XxxError: Error — no NSError, no try? on writes"

elif [[ "$BASENAME" == *Factory* ]] || echo "$FILE" | grep -qE "/DI/"; then
    echo "  DI: Factory types are enum, no instances — wire deps only, no business logic"
    echo "  DI: AppFactory → PresentationFactory → DataFactory hierarchy"

elif [[ "$BASENAME" == *Manager* ]]; then
    echo "  MANAGER: domain logic only — no URLSession, no disk I/O"
    echo "  DI: all deps injected as protocols — no Date(), Calendar.current, UUID() inline"
    echo "  ERROR: typed errors propagated — no try? on critical paths"

elif [[ "$BASENAME" == *Tests* || "$BASENAME" == *Spec* ]]; then
    echo "  TEST: @Suite struct (not class), @Test, #expect — no XCTAssert*"
    echo "  TEST: Mock prefix for test doubles — not Fake/Stub/Spy"
    echo "  TEST: @Test @MainActor for ViewModel tests"
    echo "  TEST: parameterized via @Test(arguments: [...]) — no duplicated test funcs"

elif [[ "$BASENAME" == *Delegate* ]] || echo "$BASENAME" | grep -qiE "Delegate$"; then
    echo "  DELEGATE: protocol must be AnyObject-constrained"
    echo "  DELEGATE: weak var delegate: (any XxxDelegate)? — always weak"
    echo "  DELEGATE: first param is sender — func foo(_ sender: OwningType, didChange:)"

else
    echo "  NAMING · COMMENT · ACCESS · STRUCTURE"
fi

# Folder structure check
if echo "$FILE" | grep -qE "/(Views|ViewModels|Controllers)/[^/]+\.swift"; then
    echo "  FOLDER: type-grouped path — Views/ViewModels go inside Presentation/<Feature>/"
fi
if echo "$FILE" | grep -qE "Utilities\.swift|Utils\.swift|Misc\.swift"; then
    echo "  FOLDER: catch-all filename — split by domain into Data/ or Common/"
fi
if echo "$BASENAME" | grep -qE "Color\+Theme" && ! echo "$FILE" | grep -q "/Theme/"; then
    echo "  FOLDER: Color+Theme.swift belongs in Theme/"
fi
if [[ "$BASENAME" == *View* || "$BASENAME" == *ViewModel* ]] && echo "$FILE" | grep -qE "/Data/"; then
    echo "  FOLDER: View/ViewModel found in Data/ — move to Presentation/<Feature>/"
fi

# Cross-cutting checks for all Swift files
if grep -qE "print\(|debugPrint\(" "$FILE" 2>/dev/null; then
    echo "  LOGGING: print()/debugPrint() found — replace with Logger(subsystem:category:)"
fi
if grep -qE "NSNotification\.Name\(\"" "$FILE" 2>/dev/null; then
    echo "  STREAM: raw NSNotification.Name string — use extension Notification.Name { static let ... }"
fi
if grep -qE "DispatchQueue\.(main|global)\(\)" "$FILE" 2>/dev/null; then
    echo "  STREAM: GCD found — replace DispatchQueue.main with @MainActor, global with @concurrent"
fi
if grep -qE "var is[A-Z][a-zA-Z]+.*Bool" "$FILE" 2>/dev/null && grep -qE "var [a-z]+\?$" "$FILE" 2>/dev/null; then
    echo "  TYPESTATE: Bool + Optional combo — consider single enum State with associated values"
fi
if grep -qE "Task \{" "$FILE" 2>/dev/null && [[ "$BASENAME" == *ViewModel* || "$BASENAME" == *Store* ]]; then
    echo "  INIT: ensure Task{} is in a func not init — init must do assignment only"
fi
