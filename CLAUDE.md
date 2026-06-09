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
```

Firebase project: `tailor-management-system-3b2e3`. Config is committed (`lib/firebase_options.dart`, `android/app/google-services.json`), so no extra setup is needed to build. Toolchain: Flutter stable 3.38.1, Dart SDK `^3.5.2`, Android compile/target SDK 36.

## Architecture

MVVM-style layering under `lib/`:

- `model/` — plain data classes with `toMap`/`fromMap` (RTDB-style) and/or `toJson`/`fromJson`/`fromFirestore` (Firestore-style) plus `copyWith`.
- `view model/` — **the folder name contains a space.** Every import of it is therefore URL-encoded as `view%20model`, e.g. `import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';`. Match this exactly or imports break.
  - `provider/` — `ChangeNotifier` view-models holding screen state and orchestrating services.
  - `services/` — Firebase data-access layer.
- `view/screen/` — screens, grouped by feature (auth, admin, customer, client, invoice, measurement, subscriptions, …).
- `view/widgets/` — shared widgets. **Some files here ending in `_model.dart` and `_card.dart` are view-models/UI, not data models** — data models live in `lib/model/`.
- `core/constant/` — `approutes/` (routing), `apptheme/` (`AppTheme.lightTheme`), and `assets/` (`AppColors`, asset path constants).

### State management
`provider` package. `main.dart` registers five global `ChangeNotifierProvider`s: `AuthProvider`, `UserSubscriptionProvider`, `ClientProvider`, `OrderProvider`, `AdminProvider`. Providers call into services and `notifyListeners()`. Several providers (notably `ClientProvider`) navigate and show toasts directly, so they take `BuildContext` as a parameter.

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

### Subscription gating
Login flow lives in `AuthProvider.checkLoginStatus`: admins go straight to the admin dashboard; clients are routed by subscription status. Free plan = `planPrice`/price `"0"` → auto-active; paid plans start `pending` until an admin approves an uploaded receipt. Plan durations map to expiry days in `AuthService.getExpiryDate`.

### PDF / printing
Invoices and receipts are generated with the `pdf` + `printing` packages (see `invoice/` and `receipts/` screens).

## Conventions

- Many default Flutter lints are **downgraded to `ignore`** in `analysis_options.yaml` (`use_build_context_synchronously`, `avoid_print`, `non_constant_identifier_names`, etc.). `print` debug statements (often with emoji prefixes) are used throughout intentionally.
- User-facing errors/status are surfaced via `Fluttertoast.showToast`, not exceptions bubbling to the UI.
- Colors come from `AppColors` (`core/assets/colors/color_assets.dart`); avoid hardcoding hex values in widgets.
