# NOVA Calculator — Technical & Design Documentation

## 1. Project Overview

**NOVA Calculator** is a modern, modular Android calculator application built with **Flutter** and **Dart**. It combines a minimalist dark-first UI (`#101114` background, `#FF9F43` orange accent) with a safe recursive-descent mathematical expression parser, local calculation history persistence, theme switching, subtle micro-animations, and haptic feedback.

---

## 2. Architecture & Code Structure

The project follows a clean separation of concerns across `lib/` and `test/`:

```text
lib/
├── main.dart                               # App entry point, orientation lock, dependency setup
├── models/
│   └── calculation_history_item.dart       # Immutable data model with JSON serialization
├── services/
│   ├── calculation_engine.dart             # Safe recursive-descent expression parser & evaluator
│   └── history_service.dart                # Local persistence using SharedPreferences
├── theme/
│   └── theme_manager.dart                  # Light/dark ThemeData & saved preference state
├── screens/
│   └── calculator_screen.dart              # Main state controller & screen layout
└── widgets/
    ├── calculator_button.dart              # Reusable animated button with haptic feedback
    ├── calculator_display.dart             # Responsive right-aligned display + DEL action
    ├── calculator_keypad.dart              # 5x4 responsive keypad grid
    └── history_sheet.dart                  # Modal bottom sheet for history viewing/reuse/clear

test/
├── calculation_engine_test.dart            # Unit tests for math, precedence, %, errors
└── calculator_widget_test.dart             # Widget tests for UI flows, DEL, AC, history, theme
```

### Why this structure?
- **Maintainability:** Each file has a single responsibility. Changing the button styling never risks breaking the math engine.
- **Testability:** `CalculationEngine` is pure Dart with no Flutter UI dependencies, so it can be unit-tested quickly and reliably.
- **Reusability:** `CalculatorButton` encapsulates pressed state, `AnimatedScale`, `AnimatedContainer`, and `HapticFeedback.lightImpact()` so every key behaves consistently.

---

## 3. Design Choices & UI/UX

- **Color Palette (`lib/theme/theme_manager.dart`):**
  - Dark background: `#101114` (deep charcoal for high contrast and low eye strain on OLED displays).
  - Accent orange: `#FF9F43` (highlights operators and the `=` CTA, creating a clear visual hierarchy).
  - Soft surface tones: `#1A1C22` for number keys and `#282B33` for function keys (`AC`, `+/-`, `%`, `History`).
  - Light theme: `#F4F5F7` background with `#FFFFFF` keys and the same `#FF9F43` accent for brand consistency.
- **Typography & Display (`lib/widgets/calculator_display.dart`):**
  - Large, right-aligned numeric display wrapped in `FittedBox(fit: BoxFit.scaleDown)` to prevent horizontal overflow on long numbers or smaller Android screens.
  - Scrollable expression preview above the result so users can always see what they evaluated.
  - Dedicated `DEL` backspace icon button beside the display, keeping the 5×4 keypad faithful to the requested layout.
- **Responsiveness:**
  - Wrapped in `SafeArea` to avoid notches and system navigation bars.
  - Uses `Expanded` with flex ratios (`flex: 3` display, `flex: 5` keypad) and nested `Expanded` rows/columns so button proportions stay balanced across screen sizes without hardcoded pixel heights.
- **Tactile Feedback (`lib/widgets/calculator_button.dart`):**
  - `AnimatedScale` (90 ms, `0.93` on press) paired with `HapticFeedback.lightImpact()` gives every tap a crisp, physical feel.
- **Accessibility:**
  - Every `CalculatorButton` is wrapped in `Semantics(button: true, label: widget.label)` for screen readers.

---

## 4. Core Implementation Details

### 4.1 Safe Expression Parser (`lib/services/calculation_engine.dart`)
Instead of using unsafe `eval`-style code execution, the app implements a **tokenizer + recursive-descent parser** following standard mathematical grammar:

```text
expression := term (('+' | '-') term)*
term       := unary (('*' | '/') unary)*
unary      := ('+' | '-') unary | primary
primary    := NUMBER | '(' expression ')'
```

Key design details:
- **Symbol normalization:** Maps UI symbols (`×`, `÷`, `−`) to `*`, `/`, `-` before tokenizing.
- **Operator precedence:** `2 + 3 × 4` evaluates to `14` (multiplication binds tighter than addition).
- **Natural percentage handling:**
  - `200 × 10%` → `200 * 0.10 = 20`
  - `100 + 10%` → `100 + (100 * 0.10) = 110`
- **Floating-point cleanup:** `formatNumber()` rounds to 10 decimal places to eliminate artifacts like `0.30000000000000004`, strips trailing zeros, and falls back to scientific notation for very large (`≥ 1e12`) or very small (`< 1e-9`) values.
- **Safe error handling:** Division by zero throws `_DivideByZeroException` and returns `"Cannot divide by zero"`. Malformed inputs (`"5 +"`, `"5..2"`, empty string) return `"Invalid expression"`.

### 4.2 Local History Persistence (`lib/services/history_service.dart`)
- Stores entries as a JSON-encoded `List<String>` under key `nova_calculator_history` in `SharedPreferences`.
- Caps stored history at **100 entries** (most recent first) to keep local storage bounded and fast.
- Skips corrupted entries safely inside a `try/catch` block during deserialization so a bad record cannot crash the app.

### 4.3 Theme Management (`lib/theme/theme_manager.dart`)
- Uses `ChangeNotifier` paired with `ListenableBuilder` in `main.dart`—lightweight state management without unnecessary external packages.
- Persists the user's choice (`'dark'` or `'light'`) in `SharedPreferences` under `nova_calculator_theme_mode`, defaulting to dark mode on first launch.

### 4.4 Calculator State Flow (`lib/screens/calculator_screen.dart`)
- Tracks `_expression`, `_displayValue`, `_isError`, `_justEvaluated`, and `_history`.
- **Chained calculations:** Pressing an operator immediately after `=` clears `_justEvaluated` and continues from the displayed result.
- **Operator replacement:** Pressing a different operator while the expression ends with an operator replaces it cleanly instead of producing invalid strings like `5+×`.
- **Decimal safety:** `_lastNumberSegment()` prevents entering multiple decimals in the same number (e.g., `5.5.2` is blocked).
- **AC & DEL:** `AC` resets the full state (and long-pressing `AC` also triggers `DEL` as a power-user shortcut alongside the visible backspace icon).

---

## 5. Testing Strategy

- **Unit tests (`test/calculation_engine_test.dart`):** Verify all core arithmetic (`25 + 15 = 40`, `50 − 20 = 30`, `12 × 5 = 60`, `100 ÷ 4 = 25`), decimals (`5.5 + 2.5 = 8`), percentages (`200 × 10% = 20`, `100 + 10% = 110`), operator precedence (`2 + 3 × 4 = 14`), division by zero, and invalid expressions.
- **Widget tests (`test/calculator_widget_test.dart`):** Use `SharedPreferences.setMockInitialValues({})` to verify branding (`NOVA`), button taps, `=`, `AC`, `DEL`, decimal entry, theme toggling, and the `History` modal sheet.

### Verification Status
In the environment where this project was created, the Flutter/Dart SDK was not installed, so `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` could not be executed there. Run them locally once Flutter is installed:

```powershell
flutter create . --platforms=android --org com.nova
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

---

## 6. Possible Interview Questions & Talking Points

1. **Why write a recursive-descent parser instead of using `eval`?**
   - Security (no arbitrary code execution), deterministic precedence rules, explicit error types (divide-by-zero vs. syntax error), and easy support for natural percentage semantics like `100 + 10% = 110`.
2. **Why `ChangeNotifier` instead of Provider/Bloc/Riverpod?**
   - The app only has one piece of global state (`ThemeMode`) and localized screen state (`CalculatorScreen`). Using built-in `ChangeNotifier` + `ListenableBuilder` keeps dependencies minimal and the code easy to read.
3. **How do you prevent UI overflow on small screens?**
   - `SafeArea` + flex-based `Expanded` layout for the keypad + `FittedBox(fit: BoxFit.scaleDown)` for the main display + horizontal `SingleChildScrollView` for long expressions.
4. **How would you extend this app next?**
   - Add a scientific mode toggle (sin, cos, tan, log, √), landscape layout support, a custom launcher icon via `flutter_launcher_icons`, and copy/paste on the display.
