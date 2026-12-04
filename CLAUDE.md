# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

A Flutter tailor-shop management app. Note the three names that all refer to this app:
- Dart package name (used in all `import` paths): `tailor_managment_system` (the misspelling is intentional and load-bearing)
- Display title: `TailorBook`
- Android applicationId: `com.goftech.Assan_Tailor`

Two user roles share one app: **admin** (operator who approves subscriptions) and **client** (the tailor-shop owner who manages their own customers/orders). Role is stored on the Firestore `users` doc and decides which dashboard/nav/drawer is shown.

## Commands

```bash
flutter pub get                      # install dependencies
flutter run                          # run on connected device/emulator
flutter analyze                      # static analysis / lint (see relaxed rules below)
flutter test                         # run all tests
flutter test test/foo_test.dart      # run a single test file
flutter test --name "pattern"        # run tests matching a name
flutter build apk                    # Android release build
flutter build ios                    # iOS build (run `pod install` in ios/ first if pods change)
dart run flutter_launcher_icons      # regenerate app launcher icons from assets/images/logo.png
flutter gen-l10n                     # regenerate lib/l10n/generated/ from the .arb files
```

Localization codegen also runs automatically on `flutter run`/`build` (`flutter: generate: true` in `pubspec.yaml`). After editing an `.arb` file, run `flutter gen-l10n` or hot-restart to refresh the generated `AppLocalizations`.

Firebase project: `tailor-management-system-3b2e3`. Config is committed (`lib/firebase_options.dart`, `android/app/google-services.json`), so no extra setup is needed to build. Toolchain: Flutter stable 3.38.1, Dart SDK `^3.5.2`, Android compile/target SDK 36.

## Architecture

MVVM-style layering under `lib/`:

- `model/` — plain data classes with `toMap`/`fromMap` (RTDB-style) and/or `toJson`/`fromJson`/`fromFirestore` (Firestore-style) plus `copyWith`.
- `view model/` — **the folder name contains a space.** Every import of it is therefore URL-encoded as `view%20model`, e.g. `import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';`. Match this exactly or imports break.
  - `provider/` — `ChangeNotifier` view-models holding screen state and orchestrating services.
  - `services/` — Firebase data-access layer.
- `view/screen/` — screens, grouped by feature (auth, admin, customer, client, invoice, measurement, subscriptions, …).
- `view/widgets/` — shared widgets. **Some files here ending in `_model.dart` and `_card.dart` are view-models/UI, not data models** — data models live in `lib/model/`.
- `core/constant/` — `approutes/` (routing), `apptheme/` (theme), `assets/` (`AppColors`, asset path constants), and `app_branding.dart` (`AppBranding` — company/footer strings printed in invoice PDFs).
- `l10n/` — localization: hand-edited `app_en.arb` (template) + `app_ur.arb`, with generated Dart in `l10n/generated/` (do not edit by hand). Config in `l10n.yaml`.

### State management
`provider` package. `main.dart` registers eight global `ChangeNotifierProvider`s. Two are constructed and `await`-loaded **before `runApp`** (so their persisted state is ready for the first frame) and passed in via `.value`: `LocaleProvider` (`loadSavedLocale`) and `OnboardingProvider` (`loadState`). The other six are created inline: `AuthProvider`, `UserSubscriptionProvider`, `ClientProvider`, `OrderProvider`, `AdminProvider`, `ShopBrandingProvider`. Providers call into services and `notifyListeners()`. Several providers (notably `ClientProvider`) navigate and show toasts directly, so they take `BuildContext` as a parameter.

### Localization (English / Urdu, RTL)
The app is fully localized via `flutter_localizations` + generated `AppLocalizations`. Read strings with `AppLocalizations.of(context).someKey`. To add a string: add the key to **`app_en.arb`** (template) and `app_ur.arb`, then `flutter gen-l10n`.

`LocaleProvider` holds the active `Locale` (`en`/`ur`, null = follow device) and persists it in `SharedPreferences`; `MaterialApp` is wrapped in a `Consumer<LocaleProvider>` so changing it re-themes the whole app. Selecting Urdu flips the UI to **RTL automatically** and switches fonts to **Nastaliq** (`NotoNastaliqUrdu`, bundled TTF). The theme is locale-aware: use `AppTheme.lightThemeFor(locale)` (not the older `AppTheme.lightTheme`) — it sets a static `_isUrdu` flag that the `AppTheme.*` text-style getters read to pick Inter vs Nastaliq. Test any UI change in both locales.

### First-run flow
`OnboardingProvider` tracks two one-time gates (`onboarding_completed`, `language_selection_completed`) in `SharedPreferences`. The launch sequence is **splash → onboarding slides → language selection → login**; the splash screen reads these flags to skip already-completed steps on later launches.

### Routing
All routes are centralized in `AppRoutes` (`core/constant/approutes/approutes.dart`): string constants + a single `onGenerateRoute` switch wired via `MaterialApp.onGenerateRoute`. Initial route is `AppRoutes.splash` (`/`). Arguments are passed as `Map<String, dynamic>` and read inside `onGenerateRoute` (e.g. `settings.arguments as Map<String, dynamic>; args['clientId']`). When adding a screen: add the route constant, add a `case`, and push with `Navigator.pushNamed(context, AppRoutes.x, arguments: {...})`.

### Data model (Firebase)
Primary store is **Cloud Firestore**. Auth is **Firebase Auth** (email/password with email verification required at sign-in).

Key Firestore collections:
- `users/{uid}` — shop profile + `role` (`admin` | `client`).
- `clients/{clientId}` — a tailor's customers, with subcollections `clients/{clientId}/orders/{orderId}` and `clients/{clientId}/measurements/{id}`. Filtered per shop by a `userId` field.
- `user_subscriptions`, `subscription_history` — subscription state per user.

⚠️ Field-naming is inconsistent across the subscription code — both snake_case (`user_id`, `subscription_status`, `end_date`) and camelCase (`userId`, `planPrice`) keys exist and are queried in different places. Check the exact key a query uses before relying on it.

⚠️ Legacy: `view model/services/client_service.dart` uses **Firebase Realtime Database** (`FirebaseDatabase.instance.ref("clients")`), and large blocks of `client_provider.dart` are commented-out RTDB code. The **active** `ClientProvider` path uses Firestore. Treat `ClientService`/RTDB as dead code unless you confirm a live caller.

### Clothing / measurement taxonomy
`model/clothing/clothing_schema.dart` is a **storage-agnostic, pure-Dart** (no Flutter imports) schema for the measurement catalog. Every field has a **stable snake_case key** (`ClothingField.key`); measurements are persisted keyed by this id, **not** by the English label, so adding/changing a language never breaks stored data. Display labels are carried inline as `LocalizedText {en, ur}` (with English fallback) rather than in the ARB files, keeping the taxonomy self-contained and Firestore-portable (today a Dart `const`; later hydratable from a `clothing_types` collection). `FieldKind` = `measurement | choice | boolean | notes`.

### Subscription gating
Login flow lives in `AuthProvider.checkLoginStatus`: admins go straight to the admin dashboard; clients are routed by subscription status. Free plan = `planPrice`/price `"0"` → auto-active; paid plans start `pending` until an admin approves an uploaded receipt. Plan durations map to expiry days in `AuthService.getExpiryDate`.

**Plan limits** (`core/constant/plan_limits.dart`): all tiers expose the same features and differ ONLY by how many customers a shop may create. `customerLimitForPlan(planName)` (case-insensitive, keyed by plan *name* — not the Firestore `customerLimit` field) is the single source of truth for enforcement, deliberately so a renamed/mis-edited plan document can't silently grant unlimited customers. Unknown names fall back to the Free limit (fail-safe); `enterprise`/`custom` return `kUnlimitedCustomers`.

### PDF / printing
Invoices and receipts are generated with the `pdf` + `printing` packages (see `invoice/` and `receipts/` screens). Footer/company text comes from `AppBranding` (`core/constant/app_branding.dart`). The shop logo is managed by `ShopBrandingProvider`, which stores the image as a **local file path** (mirroring the `profileImgUrl` pattern) — cached in `SharedPreferences` (`shop_logo_path`) and persisted to Firestore `users/{uid}.shopLogoPath`; no Firebase Storage is used.

## Marketing site and screenshots

- `site/`: the landing page, Next.js (App Router) with `output: 'export'`. `npm install`, then `npm run dev` to preview and `npm run build` to write static files to `site/out/` for any static host. Facts, plans, measurement fields, tour copy and FAQ live in `site/src/data/site.ts`; feature-page copy (`/features/*`, `/pricing/`) lives in `site/src/data/features.ts`. Only claim what `lib/` actually does. The site's public name is the Play Store name, Assan Tailor, served at `https://assantailor.goftechsolutions.com/` (`BASE`).
- `store_assets/web_screens/`: the app's screens rebuilt as HTML from the Dart code, used as the site's screenshots. Shared chrome is in `mobile.css` and `shell.js`, icon classes come from `icons.css` (regenerate with `node gen-icons.js`), and all demo values come from `DEMO_DATA.md`. `mobile-*-ur.html` screens are Urdu (`<html lang="ur">`, `dir="rtl"` on `.screen`). `node render.js [filter]` renders `mobile-*.html` with headless Chrome to `site/public/screenshots/` as PNG and WebP (needs Python with Pillow).

## Conventions

- Many default Flutter lints are **downgraded to `ignore`** in `analysis_options.yaml` (`use_build_context_synchronously`, `avoid_print`, `non_constant_identifier_names`, etc.). `print` debug statements (often with emoji prefixes) are used throughout intentionally.
- User-facing errors/status are surfaced via `Fluttertoast.showToast`, not exceptions bubbling to the UI.
- Colors come from `AppColors` (`core/assets/colors/color_assets.dart`); avoid hardcoding hex values in widgets.
- User-facing strings should come from `AppLocalizations` (both `app_en.arb` and `app_ur.arb`), not hardcoded literals — otherwise they won't translate or render correctly in Urdu/RTL.
