# PocketPantry — Build Plan

GIN528 Final, Part 1 (take-home). Deadline **Thu 03 Dec 2026, 09:30**.

## 1. Personal rules (student ID 202400563)

| Rule | Derivation | Value |
|---|---|---|
| A. Soon threshold | last digit **3** → table "3 or 8" | **5 days** |
| B. Sort order | second-to-last digit **6** → even | **By expiry date** (fewest days left first, ties A–Z by name) |
| C. Extra field | 2+0+2+4+0+0+5+6+3 = **22**, 22 mod 3 = **1** | **Storage location** (Fridge / Freezer / Pantry) |

All three live in one file: `lib/core/config/student_rules.dart`. The app and the tests read them from there.

## 2. Target platforms

| Platform | Why | How |
|---|---|---|
| Android | Required by the exam (APK) | `flutter build apk --release` |
| iOS | Same codebase, free | needs full Xcode |
| macOS | Run on your Mac | needs full Xcode (`flutter run -d macos`) |
| Windows | Colleague's PC | `flutter run -d windows` (Visual Studio 2022 + "Desktop development with C++") |
| Web | Quick preview only | `flutter run -d chrome` |

Plugin choices are restricted to packages that support **all** of these: `shared_preferences`, `http`, `provider`, `intl`. No camera / native-only plugins, so the Windows build works with zero extra setup.

## 3. Architecture

Feature-light, layered, dependency-light (every line must be explainable in Part 2).

```
lib/
├── main.dart                     # bootstraps storage + controller, runs the app
├── app.dart                      # MaterialApp, light/dark themes, home screen
├── core/
│   ├── config/student_rules.dart # Rules A, B, C (single source of truth)
│   ├── theme/                    # design tokens: colors, spacing, radii, motion, ThemeData
│   ├── glass/                    # Liquid Glass widget kit (surface, buttons, field, dialog…)
│   └── utils/date_utils.dart     # calendar-day math (DST-safe)
├── domain/                       # pure Dart, no Flutter UI: easy to unit-test
│   ├── pantry_item.dart          # model + JSON
│   ├── storage_location.dart     # Fridge / Freezer / Pantry
│   ├── expiry_status.dart        # Rule 1: Expired / Soon / OK + days text
│   ├── pantry_sorter.dart        # Rule B comparator
│   └── item_validators.dart      # form rules (name, date, location, barcode)
├── data/
│   ├── pantry_repository.dart    # abstract interface
│   ├── local_pantry_repository.dart  # shared_preferences JSON implementation
│   └── barcode_lookup_service.dart   # Open Food Facts web service
└── presentation/
    ├── pantry_controller.dart    # ChangeNotifier: load/add/update/delete, sorted list, counts
    ├── screens/
    │   ├── pantry_list_screen.dart
    │   ├── item_form_screen.dart     # add + edit
    │   └── item_detail_screen.dart
    └── widgets/                  # pantry-specific widgets (row, status pill, ring, empty state…)
```

**Data flow:** Screen → `PantryController` (provider) → `PantryRepository` → shared_preferences.
Barcode: Form → `BarcodeLookupService` → returns a sealed `LookupResult` (`LookupFound`, `LookupNotFound`, `LookupFailed`), so the UI maps each case to exactly one message.

**Testability:** today's date is injected (`DateTime Function() clock`), the HTTP client is injected (`http.MockClient` in tests), storage uses `SharedPreferences.setMockInitialValues` in tests.

## 4. Feature checklist (exam §3)

| # | Requirement | Where |
|---|---|---|
| 1 | Status rule (daysLeft <0 Expired, 0..5 Soon, >5 OK) | `domain/expiry_status.dart` |
| 2 | List: name, status label (red/amber/green), days text, storage location, sorted, title `PocketPantry (n)`, empty text, add button | `pantry_list_screen.dart` |
| 3 | Add/Edit form: name required ≤40, date picker (no past when adding), location required, errors next to fields, nothing saved until valid | `item_form_screen.dart` |
| 4 | Barcode lookup: optional field + **Look up** button, spinner + disabled while waiting, `Product not found`, `No connection, try again` | `barcode_lookup_service.dart` + form |
| 5 | Detail: all fields, Edit, Delete → dialog `Delete <name>?` Cancel / Delete | `item_detail_screen.dart` |
| 6 | Persistence across restarts | `local_pantry_repository.dart` |
| 7 | ≥4 automated tests (status −1/0/5/6, sort + tie-break) | `test/` |

## 5. Design system — "Liquid Glass"

Apple's Liquid Glass, rebuilt in pure Flutter (no Impeller-only shaders, so it also renders on Windows):

- **Layers:** vivid slowly-drifting colour field (background) → translucent glass panes (content) → floating glass controls (actions). Glass is only used for surfaces that float above content, as Apple recommends.
- **Glass recipe:** `BackdropFilter` (blur σ≈22 + saturation boost 1.6) → tint gradient (light from top-left) → **specular rim** (gradient-stroked border, bright top-left edge, faint bottom-right) → inner top sheen → soft drop shadow. Every pane reads its own backdrop: `BackdropGroup` was tried for the list rows, but on Impeller it stopped the top bar from blurring rows scrolled under it.
- **Colour tokens** (ThemeExtension, light + dark): accent glacier blue; semantic status colours Expired red / Soon amber / OK green, always paired with an icon + word (never colour alone); text contrast ≥ 4.5:1 on glass in both modes.
- **Type:** platform system font (SF Pro on Apple, Segoe UI on Windows, Roboto on Android); large-title header, tabular figures for numbers; 16 pt body minimum.
- **Spacing:** 4/8 pt rhythm (4, 8, 12, 16, 20, 24, 32). Radii: 14 (fields), 22 (cards), 999 (pills).
- **Motion:** 150–300 ms, spring-like `Curves.easeOutCubic` / `easeOutBack` for press-release, staggered list entrance (40 ms), Hero transition row → detail, press-scale 0.96. All animation respects *reduce motion*.
- **Touch:** all targets ≥ 44×44, 8 pt gaps; desktop gets hover highlights + pointer cursor, `Ctrl/⌘ + N` to add.
- **Layout:** content column max 640 px centred on desktop/tablet, safe-area aware on phones.

## 6. UX extras (beyond the spec, low-risk)

- Summary strip with Expired / Soon / OK counts that doubles as a glass segmented **filter** (list order still follows Rule B).
- "Freshness ring" on every row: days-left number inside a ring coloured by status.
- Quick date chips in the form (+3 days, +1 week, +2 weeks) next to the date picker.
- Undo toast after delete; haptic feedback on save/delete (mobile).
- Statuses refresh when the app resumes (a new day may have started).
- "My rules" sheet (info button) showing Rules A/B/C.

## 7. Tests

- `status_rule_test.dart` — −1 → Expired, 0 → Soon, 5 → Soon, 6 → OK, + days text.
- `sort_rule_test.dart` — fewest days first, same-day tie-break A–Z (case-insensitive), input not mutated.
- `validators_test.dart` — name required / ≤40, date required / not past when adding, location required.
- `barcode_lookup_test.dart` — found, status 0, empty name, HTTP 404, network error.
- `repository_test.dart` — save → reload round-trip.
- `widget_test.dart` — empty state + title count; add flow shows validation errors.

## 8. Milestone commits

1. `chore: scaffold Flutter project for Android, iOS, macOS, Windows and web`
2. `feat(domain): status rule, sort rule, validators and pantry model`
3. `test: status, sort, validator, barcode and repository tests`
4. `feat(ui): liquid glass design system`
5. `feat: list, add/edit, detail screens with barcode lookup and persistence`
6. `docs: README with rules, run instructions and screenshots`

## 9. Status

Done: all 7 required features, 45 passing tests, Android debug + release APK verified on an Android 16 emulator (real Open Food Facts lookup, persistence across restart, light + dark mode).

## 10. Remaining for the student (cannot be automated here)

- Install full Xcode to run on macOS/iOS (this Mac only has Command Line Tools).
- Push to a public GitHub repo; keep committing over the 24 h window.
- Take screenshots of each screen, record the ≤3 min demo, upload APK + video, submit links.
