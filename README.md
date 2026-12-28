# ShopBase

ShopBase is a Flutter app for small shops in dual-currency (USD / LBP)
markets. It combines a point of sale, inventory across several locations and
a light CRM in one phone app. It works offline and syncs with Supabase when
there is a connection. Android is the main target, and the app is available
in English and Arabic (right-to-left).

> Package name: `crm_pos`. Status: pilot.

---

## Features

- **Point of sale**
  - Product grid with categories and search, and a cart with quantities and
    price overrides.
  - Cash in USD or LBP with change in either currency, card payments, and
    cash + card split payments.
  - LBP change rounding chosen by the owner.
  - On-screen receipts, also shareable on WhatsApp.
  - Sales history, plus full and partial refunds with refund receipts.
- **Inventory**
  - Product catalog with cost and sell prices and low-stock alerts.
  - Several inventories (locations), with stock and prices per location.
  - Stock adjustments, and stock transfers between locations.
- **Customers (CRM)**
  - Customer profiles with phone numbers, tags and order history.
  - Overview charts: revenue, orders, new customers, average order value and
    top products.
- **Team**
  - The owner invites staff by email.
  - Each staff member gets their own permissions and access to specific
    locations.
- **Business**
  - Dashboard with today's sales, the month's financials, inventory value and
    the best seller.
  - Expenses, both recurring and one-off.
  - Settings in an animated side menu: business profile, exchange rate,
    change rounding, staff, tags and language.
- **Languages:** English and Arabic.
  - The app follows the phone's language, and can be switched in the side
    menu.
  - Every screen, receipt, WhatsApp message and error message is
    translated, and Arabic is laid out right-to-left.
  - Names the shop types (products, customers, tags…) stay as typed, and
    digits are Western (0-9).

## Tech stack

| Area | Choice |
|---|---|
| UI | Flutter (Material 3), Inter + Noto Sans Arabic fonts |
| State | Riverpod 2 (classic providers, no code generation) |
| Local database | Drift (SQLite) |
| Backend | Supabase (auth, Postgres, realtime) |
| Translations | Flutter `gen-l10n` (`lib/l10n/*.arb`) |

## How it works

ShopBase is **offline-first**.
- **Local first:** products, stock, locations, transfers, sales, refunds and
  customers are saved on the phone first.
- **Sync queue:** every change is also queued in a `sync_queue` table, in the
  same database transaction.
- **Sync engine (`lib/sync/`):**
  - pushes queued changes in order, then pulls changes made on other devices;
  - stock changes are sent as plus/minus amounts, so two devices can't
    overwrite each other;
  - when the server refuses a change, it is undone on the phone and the user
    is told why.
- **When it syncs:**
  - when the app starts;
  - when the phone comes back online;
  - shortly after a local change;
  - every 45 seconds;
  - when the app returns to the screen.
- **Online only:** staff management, expenses, tags and the analytics talk to
  Supabase directly.

More detail is in [`ARCHITECTURE.md`](ARCHITECTURE.md) and
[`CLAUDE.md`](CLAUDE.md).

## Getting started

### Prerequisites
- Flutter 3.47 or later (Dart 3.11 or later)
- Android Studio or the Android SDK, for builds and the emulator

### Run it
```bash
flutter pub get      # also generates the translation code
flutter run          # debug build on a connected phone or emulator
```

### Supabase
The Supabase URL and publishable key are set in `lib/main.dart`
(`Supabase.initialize`). Point them at your own project to use a different
backend.

## Common commands

```bash
flutter analyze                               # lints (flutter_lints)
flutter test                                  # all tests
flutter test test/sync_queue_repository_test.dart   # one file
flutter test --plain-name "detects failed entries"  # one test by name

# After changing Drift tables (lib/database/app_database.dart):
dart run build_runner build --delete-conflicting-outputs

# After editing lib/l10n/app_en.arb or app_ar.arb (flutter pub get also does it):
flutter gen-l10n

flutter build apk --release   # -> build/app/outputs/flutter-apk/app-release.apk
```

**Translations**
- **New text:** add it to both `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`,
  then run `flutter gen-l10n`. The generated files are committed.
- **Errors shown to users:** throw `AppError((l) => l.someKey)`
  (`lib/utils/app_error.dart`) and show them with `errorText(e)`
  (`lib/utils/error_text.dart`), so they follow the app's language.
- **Emails, phone numbers and amounts:** show them with `LtrText` or
  `ltrInline` (`lib/widgets/ltr_text.dart`) so they stay left-to-right
  inside Arabic text.

**Tests**
- **Local tests:** most run against an in-memory Drift database.
- **Layout tests:** they check every main screen for overflow on 4 phone and
  tablet sizes, with and without the keyboard, at 200% text, and in both
  English and Arabic.
- **Live tests:** `test/supabase_connection_test.dart` and
  `test/full_staff_realtime_test.dart` talk to the real Supabase backend.

## Backend tables

The Supabase tables the app uses:

| Area | Tables |
|---|---|
| Business and team | `businesses`, `business_members`, `staff_invitations` |
| Locations and stock | `inventories`, `inventory_stock`, `inventory_access`, `products`, `stock_transfers`, `stock_transfer_items` |
| Sales | `sales`, `sale_items`, `sale_refunds`, `sale_refund_items` |
| Customers | `customers`, `tags`, `customer_tags` |
| Money out | `expenses` |

Recent schema changes are in [`supabase/migrations/`](supabase/migrations/).
Run them in the Supabase SQL editor before installing a build that needs
them.

## Project docs

| File | What it holds |
|---|---|
| [`docs/future-enhancements.md`](docs/future-enhancements.md) | Agreed ideas that were postponed, and what to check before building them |
| [`docs/known-issues.md`](docs/known-issues.md) | Known bugs, with cause and planned fix |
| [`docs/sync-test-plan.md`](docs/sync-test-plan.md) | Manual test plan for offline sync |
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Folder layout and main flows |

## Current limitations

- The exchange rate is set by hand in the side menu. There's no live rate.
- Receipts are shown on screen and shared on WhatsApp. There's no Bluetooth
  receipt printer yet.
- Pilot release APKs are signed with the debug keys
  (`android/app/build.gradle.kts`). Add a real signing key before publishing
  to a store.
- Error texts the server sends that the app doesn't know yet are shown as
  they come, in English.
