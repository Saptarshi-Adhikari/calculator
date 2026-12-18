# NOVA Calculator

A modern, responsive Android calculator built with **Flutter** and **Dart**. Designed with a clean modular architecture, a safe recursive-descent expression parser, local calculation history persistence, and dark/light theme support.

---

## Features

- **Modern UI & UX:** Dark-first palette (`#101114` background, `#FF9F43` orange accent) with instant **light/dark theme switching** (saved locally).
- **Safe Expression Parser:** Custom recursive-descent tokenizer/parser with proper operator precedence, decimals, unary `+/-`, parentheses, and natural percentage calculations (`200 × 10% = 20`, `100 + 10% = 110`)—no unsafe `eval`.
- **Full Calculator Controls:** `AC` (clear all), `DEL` (backspace), chained calculations, and safe division-by-zero / invalid expression handling.
- **Persistent History:** Stores up to 100 recent calculations locally via `SharedPreferences`. Tap any entry to reuse its result, or clear history in one tap.
- **Tactile & Accessible:** Subtle button scale animations, haptic feedback, `Semantics` labels, and overflow-safe responsive layout (`SafeArea`, flex grids, `FittedBox`).

---

## Project Structure

```text
lib/
├── main.dart                         # Entry point & app setup
├── models/
│   └── calculation_history_item.dart # Immutable model with JSON serialization
├── services/
│   ├── calculation_engine.dart       # Recursive-descent expression parser
│   └── history_service.dart          # Local persistence via SharedPreferences
├── theme/
│   └── theme_manager.dart            # Dark/light themes & saved preference
├── screens/
│   └── calculator_screen.dart        # Main state & screen layout
└── widgets/
    ├── calculator_button.dart        # Reusable animated button + haptics
    ├── calculator_display.dart       # Responsive display + DEL button
    ├── calculator_keypad.dart        # 5x4 responsive keypad grid
    └── history_sheet.dart            # Modal history sheet

test/
├── calculation_engine_test.dart      # Unit tests for math & edge cases
└── calculator_widget_test.dart       # Widget tests for UI flows
```

For a detailed breakdown of design choices, parser grammar, and architecture, see [DOCUMENTATION.md](DOCUMENTATION.md).

---

## Keypad Layout

| | | | |
| :---: | :---: | :---: | :---: |
| AC | +/- | % | ÷ |
| 7 | 8 | 9 | × |
| 4 | 5 | 6 | − |
| 1 | 2 | 3 | + |
| History | 0 | . | = |

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable)
- Android SDK & Java 21 (bundled with Android Studio)

### Run & Build

```powershell
# Generate Android platform files if not already present
flutter create . --platforms=android --org com.nova

# Install dependencies
flutter pub get

# Analyze & run tests
flutter analyze
flutter test

# Build release APK
flutter build apk --release
```

The release APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

---

## Testing

Unit and widget tests cover:
- Basic arithmetic (`25 + 15 = 40`, `50 − 20 = 30`, `12 × 5 = 60`, `100 ÷ 4 = 25`)
- Decimals (`5.5 + 2.5 = 8`)
- Percentages (`200 × 10% = 20`, `100 + 10% = 110`)
- Operator precedence (`2 + 3 × 4 = 14`)
- Division by zero & invalid expressions
- `AC`, `DEL`, decimal input, theme switching, and history sheet
