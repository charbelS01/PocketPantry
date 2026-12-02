# PocketPantry

**Charbel Tanios Salloum — Student ID 202400563**
GIN528 Mobile Programming · Final Exam Part 1 (take-home) · Fall 2026/2027

PocketPantry records the food you have at home and shows what expires soon, so you use it in time.
It is built with Flutter in a *Liquid Glass* style (translucent, blurred glass panes over a soft, moving colour field).

## My three rules

| Rule | How I got it from my ID `202400563` | Value |
|---|---|---|
| **A. Soon threshold** | Last digit is **3** → the table column "3 or 8" | **5 days** |
| **B. Sort order** | Second-to-last digit is **6**, which is even | **By expiry date** — fewest days left first; same days left → A–Z by name |
| **C. Extra field** | 2+0+2+4+0+0+5+6+3 = **22**; 22 ÷ 3 = 7 remainder **1** | **Storage location** — Fridge, Freezer or Pantry, chosen from a list, shown as the word |

All three live in one place, [`lib/core/config/student_rules.dart`](lib/core/config/student_rules.dart), and the app and the tests read them from there.

Status rule: `daysLeft = expiry date − today` (calendar days). `daysLeft < 0` → **Expired**, `0…5` → **Soon**, `> 5` → **OK**.

## Framework and why

**Flutter 3.47 / Dart 3.13.**

- One codebase runs on Android (APK for the exam), iOS, **macOS and Windows** — my teammate can run it on Windows with the same code.
- Hot reload made iterating on the custom glass UI fast.
- Everything visual is drawn by Flutter itself, so the Liquid Glass look (backdrop blur, specular rim, animated background) is identical on every platform; no native UI code is needed.
- First-class testing (`flutter_test`) for unit and widget tests.

Packages (all support Android, iOS, macOS, Windows and web): `provider` (state), `shared_preferences` (storage), `http` (web service), `intl` (date formatting).

## Features

| # | Requirement | Where |
|---|---|---|
| 1 | Status rule | [`domain/expiry_status.dart`](lib/domain/expiry_status.dart) |
| 2 | List screen: name, status label (Expired red / Soon amber / OK green), days text, storage location, Rule B order, title `PocketPantry (n)`, empty message, add button | [`pantry_list_screen.dart`](lib/presentation/screens/pantry_list_screen.dart) |
| 3 | Add / Edit form: name required (≤ 40), date picker (no past date when adding), storage location required, error under each field, nothing saved until valid | [`item_form_screen.dart`](lib/presentation/screens/item_form_screen.dart), [`item_validators.dart`](lib/domain/item_validators.dart) |
| 4 | Barcode lookup (Open Food Facts) with spinner + disabled button, *Product not found*, *No connection, try again* | [`barcode_lookup_service.dart`](lib/data/barcode_lookup_service.dart) |
| 5 | Detail screen: all fields, Edit, Delete → dialog *Delete &lt;name&gt;?* with Cancel / Delete | [`item_detail_screen.dart`](lib/presentation/screens/item_detail_screen.dart) |
| 6 | Persistence (shared_preferences, JSON) | [`local_pantry_repository.dart`](lib/data/local_pantry_repository.dart) |
| 7 | Automated tests | [`test/`](test) — 45 tests |

Extras: status summary that doubles as a filter, a "freshness ring" per item, quick date chips (+3 days, +1 week…), undo after delete, unsaved-changes guard, light & dark mode, *reduce motion* support, keyboard shortcuts on desktop (Ctrl/⌘+N add, Ctrl/⌘+S save, Esc cancel), screen-reader labels, and a "My rules" info dialog.

## Architecture

```
lib/
├── main.dart                 loads saved items, starts the app
├── app.dart                  MaterialApp, themes, providers
├── core/
│   ├── config/               StudentRules (A, B, C)
│   ├── theme/                design tokens + light/dark GlassPalette
│   ├── glass/                Liquid Glass widget kit
│   └── utils/                calendar-day maths, platform insets
├── domain/                   pure Dart: model, status rule, sort rule, validators
├── data/                     storage (shared_preferences) + Open Food Facts client
└── presentation/
    ├── pantry_controller.dart  ChangeNotifier holding the list
    ├── screens/              list, form (add/edit), detail
    └── widgets/              row card, status pill, freshness ring…
```

Screens → `PantryController` (provider) → `PantryRepository` → shared_preferences.
The domain layer has no Flutter UI code, so the rules are unit-tested directly. "Today" and the HTTP client are injected, so tests are deterministic and never touch the network.

## How to run the app

Prerequisite: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47 or newer (`flutter doctor` should be green for your platform).

```bash
git clone <this repository>
cd MobileFinalProject
flutter pub get
```

| Platform | Command | Notes |
|---|---|---|
| Android phone / emulator | `flutter run` | start an emulator (`flutter emulators --launch <name>`) or plug in a phone first; with several devices, pick one from `flutter devices` and run `flutter run -d <device id>` |
| Android APK | `flutter build apk --release` | output: `build/app/outputs/flutter-apk/app-release.apk` |
| Windows | `flutter run -d windows` | needs Visual Studio 2022 with the *Desktop development with C++* workload |
| macOS | `flutter run -d macos` | needs Xcode + CocoaPods |
| iOS simulator | `open -a Simulator`, then `flutter run` | needs Xcode |

Test barcode: **3017624010701** (Nutella).

## How to run the tests

```bash
flutter test
```

- [`status_rule_test.dart`](test/status_rule_test.dart) — daysLeft −1 → Expired, 0 → Soon, 5 (threshold) → Soon, 6 (threshold + 1) → OK; days text.
- [`sort_rule_test.dart`](test/sort_rule_test.dart) — fewest days first, same-day tie-break A–Z (case-insensitive).
- [`validators_test.dart`](test/validators_test.dart) — name required / 40 chars, no past date when adding, location required.
- [`barcode_lookup_test.dart`](test/barcode_lookup_test.dart) — found, status 0, empty name, offline, server error, bad JSON.
- [`persistence_test.dart`](test/persistence_test.dart) — items survive a "restart".
- [`widget_test.dart`](test/widget_test.dart) — empty state, sorted list with the 3 statuses, form errors, add, lookup messages, delete dialog.

## Screenshots

| List | Add (validation) | Barcode lookup |
|---|---|---|
| ![List](docs/screenshots/list.png) | ![Form errors](docs/screenshots/form_errors.png) | ![Lookup](docs/screenshots/lookup_found.png) |

| Detail | Delete dialog | Empty |
|---|---|---|
| ![Detail](docs/screenshots/detail.png) | ![Delete](docs/screenshots/delete_dialog.png) | ![Empty](docs/screenshots/empty.png) |

Dark mode follows the system setting:

<img src="docs/screenshots/dark_mode.png" alt="Dark mode" width="300">

## One thing I would improve

Scan the barcode with the camera instead of typing it (e.g. with `mobile_scanner`), and send a local notification the day an item becomes *Soon*. I kept the camera out for now because the scanner plugin does not support Windows, and the app had to run on my teammate's Windows PC.
