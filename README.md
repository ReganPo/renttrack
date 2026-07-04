# RentTrack — Frontend (Flutter)

This is the MVP frontend for RentTrack, built in Flutter so it runs on both Android and iOS from one codebase.

It currently runs entirely on **mock in-memory data** (see `lib/data/app_store.dart`) — no backend yet. That means you can run it immediately and click through every MVP screen, but data resets each time the app restarts. Wiring it to the real Node.js/Express + PostgreSQL API is the next step.

## What's included (MVP screens)

- **Auth**: Splash, Login, Register, Forgot Password, Email Verification
- **Dashboard**: Total Properties, Total Units, Occupied/Vacant, Expected/Collected Income, Outstanding Balance, Vacant units list
- **Properties**: List, Add, Detail (with its units), Delete (cascades to units/tenants/payments)
- **Units**: Add, Mark Vacant/Occupied, Delete (inside Property Detail)
- **Tenants**: List, Add (assign to a vacant unit), Detail (balance + payment history), Remove
- **Payments**: Record Payment, Payment History, Unpaid tenants view, Receipt screen
- **Reports**: Monthly Revenue (Expected / Collected / Balance + collection rate), PDF/Excel export buttons (stubbed)
- **Settings**: Profile view/edit, Log out

## Project structure

```
lib/
  main.dart                  # app entry point
  theme/app_theme.dart       # colors, typography, component theming
  models/models.dart         # Landlord, Property, Unit, Tenant, Payment
  data/app_store.dart        # in-memory mock "backend" (ChangeNotifier)
  utils/formatters.dart      # currency/date formatting (UGX)
  widgets/shared_widgets.dart# StatCard, AppCard, StatusPill, EmptyState, etc.
  screens/
    splash_screen.dart
    home_shell.dart          # bottom-nav shell (Dashboard/Properties/Tenants/Payments/Reports)
    dashboard_screen.dart
    auth/                    # login, register, forgot password, email verification
    properties/               # list, add, detail, add unit
    tenants/                  # list, add, detail
    payments/                 # list, add/record, receipt
    reports/                  # monthly revenue report
    settings/                 # profile + logout
```

## Running it

You'll need the Flutter SDK installed locally (this sandbox doesn't have it, so the code hasn't been compiled here — review it, and run/fix on your machine if needed).

```bash
# 1. Install Flutter: https://docs.flutter.dev/get-started/install

# 2. From inside this project folder, generate the native Android/iOS platform folders
#    (flutter create preserves your existing lib/ and pubspec.yaml)
flutter create .

# 3. Get dependencies
flutter pub get

# 4. Run on a connected device/emulator
flutter run
```

If `flutter create .` asks to overwrite `pubspec.yaml`, say no — ours already has the right config (no external pub.dev packages are required, intentionally, so it runs without any extra setup).

## Notes / known simplifications (by design, for this frontend-first pass)

- **No backend yet.** `AppStore` is a singleton `ChangeNotifier` holding everything in memory, seeded with sample Kampala properties/tenants/payments so the UI isn't empty on first run. Swapping it for real API calls (Node/Express + PostgreSQL per your stack) is the natural next step — the screens already call store methods like `addProperty`, `addPayment`, etc., so you mostly just need to make those methods hit your API instead of mutating a list.
- **No JWT/session handling yet** — Login/Register just simulate a network delay and navigate. Auth wiring comes with the backend.
- **PDF/Excel export and Mobile Money are stubbed** (show a "coming soon" snackbar) — these are your Phase 2 items.
- **Outstanding balance logic is simplified**: it compares a tenant's total payments in the current month against their unit's rent. As flagged in the dev plan review, you'll want a proper `Lease`/`TenancyPeriod` model before this goes to production, to correctly handle mid-month move-outs, multi-month payments, and partial payments.

## Suggested next steps

1. Stand up the Express + PostgreSQL backend matching the data models in `lib/models/models.dart`.
2. Replace `AppStore`'s in-memory lists with real HTTP calls (consider keeping the same method signatures so screens don't need to change).
3. Add JWT storage (e.g. `flutter_secure_storage`) and wire it into Login/Register/session persistence.
4. Implement real PDF/Excel export and receipt sharing.
