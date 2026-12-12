# Autivo — Full Engineering Review & Completion Plan

**Repository:** `C:\Users\khalil\Desktop\autivo`
**Reviewed commit:** `f12b778` — "first commit" (working tree clean)
**Review date:** 2026-10-30
**Toolchain:** Flutter 3.41.7 · Dart 3.11.5
**Scope:** the entire Flutter client (~100 Dart files under `lib/`, 4 test files, Android/iOS config, assets, localization). The backend is **not** in this repository, so API behaviour is assessed from the client contract only.

### Verification performed

| Check | Result |
|---|---|
| `flutter analyze` | ✅ **No issues found** (72.5 s) |
| `flutter test` | ✅ **52/52 tests pass** |
| Git working tree | ✅ clean; single commit |
| Device / emulator run | ❌ not performed (static review + tests only) |
| Backend contract test | ❌ not possible (backend not in repo) |

> Caveat: runtime layout, overflow, RTL, and platform-plugin behaviour are inferred from code, not observed on a physical device. Everything else below is directly evidenced by the source.

---

## Table of contents

1. [Executive verdict](#1-executive-verdict)
2. [Product scope and feature inventory](#2-product-scope-and-feature-inventory)
3. [Architecture review](#3-architecture-review)
4. [Quality gates and repository hygiene](#4-quality-gates-and-repository-hygiene)
5. [Issues — P0 release blockers](#5-issues--p0-release-blockers)
6. [Issues — P1 functional defects](#6-issues--p1-functional-defects)
7. [Issues — P2 quality, UX, and scale](#7-issues--p2-quality-ux-and-scale)
8. [Issues — P3 enhancements](#8-issues--p3-enhancements)
9. [What is done well](#9-what-is-done-well)
10. [Badly managed aspects](#10-badly-managed-aspects)
11. [Completion plan](#11-completion-plan)
12. [Testing strategy](#12-testing-strategy)
13. [Release checklist](#13-release-checklist)
14. [Risk register](#14-risk-register)
15. [Quick wins, in order](#15-quick-wins-in-order)
16. [Appendix — hotspots, routes, dependencies](#16-appendix--hotspots-routes-dependencies)

---

## 1. Executive verdict

Autivo is a **well-structured prototype with a real architecture and unusually good hygiene for a first commit**, but it is **not release-ready**. The skeleton — feature-based layering, GetIt DI, GoRouter guards, typed `Result<T>` errors, centralized design tokens, trilingual slang localization, and a small but meaningful test suite — is stronger than the average Flutter MVP. The gap is in **finishing**: several headline features are UI-only or half-wired, several release/security configurations are missing, and the state-management model creates predictable race conditions.

**Scorecard**

| Dimension | Score | Comment |
|---|---:|---|
| Architecture | 7.5 / 10 | Clear layers, but `domain` depends on `data` and UI models are not isolated |
| Code quality | 7 / 10 | Clean analyze, good comments, some very large files and stringly-typed data |
| Feature completeness | 5 / 10 | Core CRUD works; headline features (VIN scan, photo upload, edit car) do not |
| Release readiness | 2.5 / 10 | Debug signing, dev URL, cleartext HTTP, no store assets |
| Security | 4 / 10 | Secure token storage is good; refresh race, offline logout, debug log leakage |
| Test confidence | 4 / 10 | 52 pure-logic tests, zero auth/network/screen/integration coverage |

**One-sentence summary:** the app looks done in screenshots, but a user who tries to scan a VIN, upload a photo, edit a car, change a unit, or sign in with Google will hit a dead end.

### Top 10 blockers

1. The dev LAN URL `http://192.168.1.21:5000/api/v1` is the default, with no fail-fast and no separate release configuration.
2. Cleartext HTTP is enabled in the **main** Android manifest; iOS ATS is not configured for the dev host.
3. Google Sign-In is not configured on Android or iOS (no `google-services.json`, no `CFBundleURLTypes`, no `serverClientId`).
4. Release builds are signed with **debug keys**; application ID, bundle ID, app icon, and splash are template defaults.
5. Image/avatar upload is not implemented; the app sends a **local filesystem path** as the car/avatar image.
6. iOS has no `NSPhotoLibraryUsageDescription` → the image picker crashes on iOS.
7. Concurrent 401 responses fail while a single request refreshes the token.
8. Any network/5xx error during `loadUser()` **logs the user out**.
9. Password change does not revoke existing sessions/refresh tokens.
10. Debug logs print `Authorization` headers and request bodies, including login passwords.

---

## 2. Product scope and feature inventory

### 2.1 What the app is supposed to do

A vehicle-management companion: garage, VIN decoding, maintenance log, per-part health, vehicle catalog, profile/preferences, three themes, and English/French/Arabic (RTL) UI, backed by a JWT REST API.

### 2.2 Status matrix

Legend: ✅ done and wired · 🟡 partial / works only in the happy path · ❌ missing or dead UI.

| Area | Feature | Status | Evidence / gap |
|---|---|---|---|
| Auth | Splash + auto-login | ✅ | `splash_screen.dart`, `tryAutoLogin()` |
| Auth | Onboarding (3 slides) | 🟡 | Placeholder Lottie circles; slide copy uses unrelated namespaces |
| Auth | Login / register | ✅ | Full forms; see password-policy bug P1-14 |
| Auth | Forgot / reset password | 🟡 | UI works; no Android App Link / iOS Universal Link |
| Auth | Google Sign-In | 🟡 | Button + backend call; platform config absent |
| Auth | Logout | ✅ | Confirmation + API call + local clear |
| Auth | Change email / password | 🟡 | Works, but no session revoke and shared error state |
| Garage | Vehicle list | ✅ | Hero + cards + empty/error/skeleton |
| Garage | Add vehicle (manual) | 🟡 | Color/engine fields absent; image is a local path |
| Garage | Vehicle detail | 🟡 | Overview/services/parts tabs; edit & copy are no-ops |
| Garage | Edit vehicle | ❌ | Edit menu item does nothing |
| Garage | Delete vehicle | ✅ | Confirmation + API + list update |
| Garage | Per-car photo | ❌ | Picker selects a file; no upload; server receives a path |
| Garage | Service-due indicator | ❌ | `Car.serviceProgress` / `isMaintenanceDue` are never used |
| Garage | Vehicle status lifecycle | ❌ | Status is always `active`; no UI to change it |
| Garage | Search / sort / filter | ❌ | Not implemented |
| VIN | Manual decode | ✅ | 17-char validation + API |
| VIN | Camera scan | ❌ | `_scanVin` is a no-op |
| VIN | Decode → Add Car prefill | ❌ | Only the VIN string is returned; decoded data is discarded |
| Maintenance | List per car + upcoming tab | ✅ / 🟡 | Upcoming tab assumes the car is already in `garageVM.cars` |
| Maintenance | Add record | 🟡 | Route `carId` is ignored; relies on global VM state |
| Maintenance | Detail / edit | ✅ | Full edit form |
| Maintenance | Delete record | ❌ | API/use case exist; no UI action |
| Maintenance | Attachments / receipts | ❌ | Not implemented |
| Parts health | Silhouette + part list | ✅ | Tappable zones, grouped list |
| Parts health | Update condition | 🟡 | Always stamps `replacedAt = now`; no date picker |
| Parts health | Delete / history | ❌ | No delete UI, no history |
| Parts health | Health score | 🟡 | 100 % when no parts are tracked; replaces lower the score |
| Parts health | Error state | ❌ | API failure renders as “no parts tracked” |
| Catalog | Makes / models / years | ✅ | Search, year bottom sheet |
| Catalog | Configurations / engines / transmissions | ✅ | Per-year data |
| Catalog | Vehicle specs (EPA/MPG/body) | ❌ | API, model, and use case exist; no UI |
| Catalog | Picker for Add Car | 🟡 | Stale make search filter; errors swallowed |
| Profile | View profile | ✅ | Name, email, provider, verification |
| Profile | Edit name / avatar | ❌ | “Personal Info” is a no-op; avatar upload is a TODO |
| Settings | Language | ✅ | Locale + server preference |
| Settings | Distance unit / currency | 🟡 | Stored but never applied to the UI |
| Settings | Theme (White/Black/Night Owl) | ✅ | Local persistence |
| Security | Sessions list | ❌ | “Active Sessions — coming soon” |
| Support | Help center | ❌ | Dead tile |
| Support | About | 🟡 | Hardcoded version and fake environment/status |
| Shell | Persistent curved bottom nav | ✅ | `/`, `/services`, `/catalog`, `/profile` |
| Platform | Deep links | ❌ | No App Links / Universal Links |
| Platform | Offline mode | ❌ | No cache/DB; offline logs out |
| Platform | Analytics / crash reporting | ❌ | None |
| Platform | Branding | ❌ | Default Flutter icon and launch screen |

---

## 3. Architecture review

### 3.1 Layering

```
lib/
├── main.dart                  WidgetsFlutterBinding → setupDependencies() → runApp
├── di.dart                    Single GetIt composition root
├── app/
│   ├── app.dart               MultiProvider + TranslationProvider + MaterialApp.router
│   ├── routes/                GoRouter config, guards, ShellRoute
│   └── theme/                 Palette, schemes, typography, spacing, motion tokens
├── core/
│   ├── config/                ApiConfig (ENV / API_BASE_URL)
│   ├── constants/             Endpoints, storage keys, fuel/part/maintenance lists
│   ├── network/               Dio BaseApi, Result<T>, ApiException, AuthInterceptor
│   ├── storage/               SecureStorageService, PrefsService (static)
│   ├── localization/          LocaleController, ThemeController
│   ├── utils/                 Formatters, validators, error localizer
│   └── widgets/               AppButton, AppTextField, cards, empty/error states…
├── data/
│   ├── models/                json_serializable DTOs (Car, Maintenance, User…)
│   ├── datasources/remote/    Thin API wrappers over BaseApi
│   └── repositories/          Repository implementations
├── domain/
│   ├── repositories/          Interfaces (import data models + Result)
│   └── usecases/              Thin, one-call use cases
├── presentation/
│   ├── viewmodels/            6 ChangeNotifier VMs + 2 controllers
│   └── views/                 Auth, garage, services, health, catalog, profile, shell
├── l10n/translations/         en / fr / ar JSON + generated strings
└── gen/                       flutter_gen assets
```

**Dependency flow:** `presentation → domain → data` is *mostly* respected, but `domain` imports `data/models` and `core/network/Result`, and views import `data/models` directly. This is a pragmatic three-layer architecture, **not** the “strict Clean Architecture” the README claims.

### 3.2 Bootstrap and dependency injection

- `main.dart` (8 lines) initializes bindings, calls `setupDependencies()`, then `runApp(AutivoApp())`.
- `di.dart` registers:
  - `ApiConfig.init()`, `PrefsService.init()`, `SecureStorageService`, `LocaleController`, `ThemeController` as lazy singletons;
  - one `Dio` instance with `AuthInterceptor` + debug `LogInterceptor`;
  - APIs, repositories, and use cases as lazy singletons;
  - `AuthViewModel` as a lazy singleton;
  - the other five view models as **factories**.
- `AutivoApp` resolves `AuthViewModel` in `initState`, builds the router, and subscribes to auth changes with `_router.refresh()`.
- `MultiProvider` at the root creates all eight controllers.

**Strengths:** one composition root, interface-based repositories, thin use cases, easy to fake in tests.

**Weaknesses:**
- The “factory” VMs are created once at the root and never disposed until app teardown, so they are **de-facto app-scoped singletons**. Every screen shares the same `_isLoading`, `_error`, and selected entities.
- If any future code calls `getIt<GarageViewModel>()`, it gets a **different instance** than the Provider tree, desynchronizing state.
- `AuthInterceptor` calls `getIt<AuthViewModel>()`, creating a hidden cycle between networking and presentation.
- `PrefsService` is registered in GetIt but every method is static — the registration is dead weight.
- `AuthViewModel` instantiates `GoogleSignIn()` directly, bypassing DI (untestable, platform-coupled).
- Root `ChangeNotifierProvider(create:)` will call `dispose()` on these GetIt-owned objects at teardown; a disposed singleton left in GetIt can bite widget tests or hot-restart flows.

### 3.3 Navigation

- `go_router` with 20 routes, a persistent `ShellRoute`, custom slide/fade transitions, and an auth guard (`redirect` in `app_routes.dart:105-117`).
- Guest routes: `/login`, `/register`, `/forgot-password`, `/reset-password`, `/onboarding`.
- `/splash` is exempt and redirects itself after bootstrap.
- Tabs: `/` and `/garage` both render `GarageScreen`; `/services`, `/catalog`, `/profile`.
- `/health?carId=…` is a child of the shell but not a tab; `MainShell._tabFor` maps it to Services.
- `/catalog/picker` returns a `CatalogVehicleSelection` via `context.pop`.
- Detail routes keep the bottom nav visible (design choice; unusual for a detail screen).

**Issues:**
- No 404/error route; an unknown path falls through to the redirect → login or a blank.
- No typed route helpers; paths are interpolated strings (`/services/${record.id}?carId=$carId`), easy to break.
- `/garage` and `/` duplicate the same screen; the guard redirects to `/garage` while the tab target is `/`.
- `/services/add` declares a `carId` query parameter that the screen **never reads** (P1-1).
- Deep links are not configured at the platform level, so password-reset emails cannot open `/reset-password?token=…` in the app.

### 3.4 State management

- `provider` + `ChangeNotifier`, one VM per domain area.
- Each VM exposes a single `isLoading`, a single `error`, and mutable domain lists.
- Screens mix local `setState` state (`_selectedCarId`, `_isEditing`, controllers) with VM state.

**Consequences:**
- **Cross-screen leakage:** opening two screens that share a VM (e.g., two car details, catalog browse + picker) can show a spinner/error from the other screen.
- **Race conditions:** concurrent calls on the same VM toggle the shared flag; the slower response can overwrite fresher data; there is no request ID or cancellation.
- **Stale error hiding:** if records already exist, a failed refresh sets `error` but the UI keeps showing the old list and never surfaces the failure.
- No immutable UI state / `AsyncValue`; impossible to represent “refreshing with data” or “failed with stale data” correctly.

### 3.5 Networking and error model

**Strong points:**
- One `BaseApi` wraps all verbs, unwraps `data`, supports `dataKey`, and returns `Result<T>`.
- `ApiException` carries `code`, `message`, `statusCode`, and `FieldIssue` details.
- UI uses `localizeApiError(code, t)` to map server codes to localized copy.
- `AuthInterceptor` refreshes the access token and retries the original request.

**Gaps:**
- No refresh queue: see P0-7.
- No proactive refresh except at app start (`isAccessTokenExpired`), so every cold request after expiry pays a 401 + refresh round trip.
- No retry/backoff, no jitter, no idempotency keys, no request cancellation on screen dispose.
- No connectivity check or offline banner.
- No multipart/upload support.
- No pagination parameters or infinite scroll.
- No response caching / ETag.
- `_fromStatusCode` does not map `400`/`422` to a validation error, so non-standard error bodies become “unknown error” and lose field messages.
- `fromDioError` maps `badCertificate`/`cancel` to “unknown”.
- No logging abstraction (only Dio's `LogInterceptor`).

### 3.6 Auth and security

- JWT access + refresh tokens in `flutter_secure_storage` (EncryptedSharedPreferences / Keychain).
- Access-token expiry stored; refresh token expiry stored but **not checked** before use.
- Refresh-token reuse detection is handled server-side per README; client maps the error.
- No biometric/app lock, no certificate pinning, no screenshot protection.
- Debug logs leak bearer tokens and credentials (P0-9).
- Offline/timeout during `loadUser` clears the session (P0-8).
- Password change does not revoke other sessions (P1-11).

### 3.7 Persistence

| Data | Store | Notes |
|---|---|---|
| Access/refresh tokens, user id, email | `flutter_secure_storage` | Good |
| First launch, language, theme | `shared_preferences` | Good |
| Server preferences (language/unit/currency) | API | Read but not applied app-wide |
| Cars/maintenance/parts/catalog | — | No local cache; every screen refetches |

`PrefsService` is entirely static, so it is hard to fake in tests and has no interface.

### 3.8 Localization

- `slang` with 3 locales and **747 strings (249 per locale)**, namespaces `common/auth/garage/catalog/services/parts/profile/errors`.
- Non-default locales (`ar`, `fr`) are **deferred imports**, keeping the initial bundle smaller.
- `LocaleController` persists the choice and updates `LocaleSettings`.
- RTL is supported at the Material level; no explicit RTL audit.

**Gaps:**
- Hundreds of hardcoded English strings remain in views, validators, error messages, status fallbacks, and formatters.
- Two localization styles coexist: `context.t` (correct) and the global `t` (used inside some widgets, e.g. catalog list builders).
- Part/fuel/maintenance labels are duplicated as hand-written maps in `formatters.dart` instead of living in slang.
- Login does not apply the user's server-side `language` preference; a new device stays in the locally stored language.
- The language screen updates the locale optimistically, but only reverts the language on failure (not the other prefs).

### 3.9 Theming and design system

- `app/theme/racing_theme.dart` is a genuine token system: palette, three color schemes (White/Black/Night Owl), typography, gradients, spacing, radii, motion.
- `ThemeController` caches the composed `ThemeData`.
- No custom font; the app uses the platform default.
- No system light/dark mode; the three themes are explicit choices.
- Fixed heights (buttons/fields) and hardcoded font sizes are likely to break with large accessibility text.
- No golden tests for the three themes.

### 3.10 Data and API layer

- DTOs use `json_serializable` and `Equatable`.
- Repository implementations are one-line delegations; use cases are one-call wrappers. This is consistent but adds ceremony without domain logic.
- Statuses and types are **strings**, not enums (`active`, `maintenance`, `original`, `worn`, `gasoline`, `flex_fuel`, …). Typos become runtime fallbacks, and `StatusBadge` prints raw values.
- `calculateHealthScore` and `CarSilhouette` use `Map<String, dynamic>` instead of typed models.
- The 30-part list is duplicated in `add_maintenance_screen.dart`, `maintenance_detail_screen.dart`, and (partially) the silhouette positions; they can drift.
- `VehicleSpec` (EPA/MPG/body/drive) is modeled and fetched but **never displayed**.
- No OpenAPI schema or contract tests; the client’s assumptions are only documented in the README.

---

## 4. Quality gates and repository hygiene

### 4.1 What passes

- `flutter analyze` → **0 issues** on a strict `flutter_lints` set.
- `flutter test` → **52/52** across:
  - `test/catalog_selection_test.dart` (selection/prefill mapping),
  - `test/catalog_viewmodel_test.dart` (search, years, loading flags),
  - `test/vin_decode_test.dart` (full/partial/EV decode, label localization),
  - `test/widget_test.dart` (app smoke test).
- Generated code (`*.g.dart`, `strings_*.g.dart`, `assets.gen.dart`) is checked in and documented in the README.

### 4.2 Repository problems

| Problem | Detail | Action |
|---|---|---|
| Stale artifact committed | `analyze_output.txt` is **673,434 bytes** of old analyzer output (errors for `LucideIcons`, `Typography`, missing `AppLoader` that no longer exist). | Delete it; add `analyze_output.txt`/`analysis_output.txt` to `.gitignore`; never commit analyzer logs. |
| Corrupted README | `README.md` contains a UTF-16LE fragment (NUL bytes) at the end and mojibake (`??`, `�`) where emoji/bullets should be. | Re-save as UTF-8 without BOM; replace emoji or drop them; proofread. |
| Documentation drift | README claims edit vehicle, per-car photos, service-due indicator, VIN auto-prefill, edit profile/avatar, Google Sign-In, currency application — all partial or missing. | Add a “Status” column or move unrealized items to Roadmap. |
| Premature version | `pubspec.yaml` says `1.0.0+1` while the app is pre-release. | Use `0.x` until store submission; automate build numbers. |
| Single commit | No history, no PR review trail, no tags. | Adopt trunk-based flow, conventional commits, protected main. |
| No CI | Nothing enforces analyze/test/format on push. | GitHub Actions matrix (see §12). |
| No release engineering | Debug signing, no flavors, no store metadata, no privacy policy. | Phase 0/3. |
| Unused dependencies | `flutter_svg`, `url_launcher`, and `path` have **zero imports** in `lib/`. | Remove or use; run `flutter pub deps` audit. |
| Generated assets | `assets/fonts/` and `assets/images/` are empty; `assets/lottie/*.json` are ~800-byte placeholder circles, not car animations. | Replace with real assets or remove the Lottie dependency. |

---

## 5. Issues — P0 release blockers

### P0-1 · Development URL is the default and can ship silently

**Evidence:** `lib/core/config/api_config.dart:3` (`kDevApiBaseUrl = 'http://192.168.1.21:5000/api/v1'`), `:17-24` (default `ENV=dev`). `di.dart:46` uses `ApiConfig.baseUrl` directly.
**Impact:** A release built without `--dart-define=ENV=prod` points at a developer's LAN. The app appears to work on that LAN and fails everywhere else. There is no fail-fast in release mode.
**Fix:**
- Resolve the URL once at startup; in `kReleaseMode`, **require** a non-dev HTTPS URL (assert/throw if `ENV=dev` or `API_BASE_URL` is HTTP).
- Split config into `AppConfig` with `environment`, `apiBaseUrl`, `isProduction`.
- Add Android/iOS flavors (`dev`, `staging`, `prod`) with matching `--dart-define`s and IDE run configurations.
- Log the resolved environment (without secrets) once at boot.
**Acceptance:** a release build with no defines refuses to start with a clear error; a staging build hits staging; no LAN IP appears in release artifacts.

### P0-2 · Cleartext HTTP enabled; iOS ATS not configured for dev

**Evidence:** `android/app/src/main/AndroidManifest.xml:7` (`android:usesCleartextTraffic="true"` in the **main** manifest, all build types). `ios/Runner/Info.plist` has no `NSAppTransportSecurity` exception for the dev host (only local networking keys).
**Impact:** Android permits plaintext to any host in production; iOS will block `http://192.168.1.21:5000` (ATS), so the dev experience is broken on iPhone.
**Fix:**
- Remove `usesCleartextTraffic` from `main`; add a `debug`/`profile` manifest overlay with a `networkSecurityConfig` that allows only the dev host, and set `cleartextTrafficPermitted="false"` for release.
- Add an iOS **Debug**-only ATS exception (`NSExceptionDomains` for the dev host) or run the backend over HTTPS with a trusted local certificate.
- Enforce HTTPS in `ApiConfig` for staging/prod.
**Acceptance:** release APK/IPA rejects HTTP; debug builds reach the dev server on both platforms.

### P0-3 · Google Sign-In is not configured on either platform

**Evidence:** `pubspec.yaml:36` includes `google_sign_in`; `auth_viewmodel.dart:124` calls `GoogleSignIn()` with no `serverClientId`; there is **no** `android/app/google-services.json`, no `CFBundleURLTypes`/`GIDClientID` in `ios/Runner/Info.plist`, and no Google URL scheme.
**Impact:** Tapping “Continue with Google” fails (platform exception / missing client ID) on real devices. The README advertises it as working.
**Fix:**
- Create Android OAuth client (SHA-1 for debug/release), add `google-services.json`, apply the Google Services Gradle plugin, or pass `serverClientId` explicitly.
- Create iOS OAuth client, add `GIDClientID` + reversed client ID URL scheme, handle `application:openURL:` in `AppDelegate`.
- Inject a `GoogleAuthService` abstraction into the VM (not `new GoogleSignIn()`), handle cancellation, `signOut` on logout, and map `PlatformException` codes.
- Hide the button behind a feature flag until configured.
**Acceptance:** Google sign-in returns an ID token on a clean Android and iOS device; cancellation is silent; logout clears the Google session.

### P0-4 · Release signing, identifiers, and branding are template defaults

**Evidence:** `android/app/build.gradle.kts:31-37` (`signingConfig = signingConfigs.getByName("debug")`, `// TODO: Add your own signing config`), `:24` (`applicationId = "com.autivo.autivo"` with a TODO), `AndroidManifest.xml:4` (`android:label="autivo"`), default 442–1443-byte Flutter launcher icons, default launch background. iOS bundle ID `com.autivo.autivo` with no team.
**Impact:** Cannot publish to Play/App Store; debug-signed release builds are rejected; default Flutter icon undermines trust.
**Fix:**
- Create a release keystore, store it outside the repo, wire `signingConfigs.release` via `key.properties` (git-ignored), enable R8/shrinking.
- Confirm final application ID and iOS bundle ID; set `DEVELOPMENT_TEAM`, provisioning profiles, and `--obfuscate --split-debug-info`.
- Add adaptive icons, monochrome icon, splash screen, and store screenshots.
- Set `android:label="Autivo"` and `CFBundleDisplayName`.
**Acceptance:** signed AAB/IPA installs on a clean device, shows correct name/icon/splash, and passes Play/App Store pre-checks.

### P0-5 · Image/avatar upload is not implemented; local paths are sent to the API

**Evidence:** `add_car_screen.dart:30-31` create `_imagePath`; `:431` sends `image: _imagePath` (e.g. `C:\Users\...\IMG_1234.jpg`) to `POST /cars`. `profile_screen.dart:305-309` picks an avatar and leaves `// TODO: Upload avatar`.
**Impact:** The backend stores an unusable client path; photos never appear; avatar editing silently does nothing. This is data corruption, not just a missing feature.
**Fix:**
- Add a `MediaService` / `POST /uploads` (multipart) or pre-signed S3 flow; return a URL.
- Compress/resize with `image_picker` (`maxWidth`, `maxHeight`, `imageQuality`) and enforce MIME/size limits.
- Send the returned URL in `CreateCarRequest.image` / `UpdateProfileParams.avatar`.
- Add upload progress, cancellation, retry, and a local placeholder while uploading.
- Add `cached_network_image` + `errorBuilder`/`placeholder` for display.
**Acceptance:** a photo selected on device is visible after app restart on a second device; no local path ever leaves the device.

### P0-6 · iOS photo permission missing

**Evidence:** `ios/Runner/Info.plist` has no `NSPhotoLibraryUsageDescription` (and no `NSCameraUsageDescription` for future VIN scanning).
**Impact:** `image_picker` crashes the app on iOS when opening the gallery.
**Fix:** add purpose strings (localized via `InfoPlist.strings`), plus `NSCameraUsageDescription` when VIN scanning lands.
**Acceptance:** gallery/camera open on iOS without a crash; App Store privacy answers match.

### P0-7 · Concurrent 401s fail during token refresh

**Evidence:** `lib/core/network/auth_interceptor.dart:37` — refresh runs only `if (statusCode == 401 && !_isRefreshing)`. If a second request 401s while `_isRefreshing` is true, the condition is false and execution falls through to `handler.next(err)` (`:66`), so the caller sees a 401 even though a fresh token is about to be available.
**Impact:** A screen that loads 2–3 endpoints in parallel (car detail loads car + parts + maintenance) will show partial failures on token expiry. Users see “session expired” errors while still logged in.
**Fix:** implement a proper single-flight refresh:
- Keep a `Future<bool>? _refreshFuture`; every 401 awaits it.
- On success, retry with the new token; on failure, clear auth once.
- Never call `handler.next(err)` for a 401 that was queued behind a successful refresh.
- Add a unit test with a mock adapter that returns 401 for two concurrent requests.
**Acceptance:** 10 parallel requests during expiry all succeed after one refresh call.

### P0-8 · Network/5xx errors log the user out

**Evidence:** `auth_viewmodel.dart:186-197` — `loadUser()` calls `_getMeUseCase`; on **any** failure it sets the error and `await _clearAuth()`. `refreshToken()` (`:200-218`) also clears auth on any failure, including timeout.
**Impact:** Opening the app offline, on a flaky network, or during a backend 500 destroys the session and forces a re-login. This is the most user-visible reliability bug.
**Fix:**
- Clear auth only for `401`/`403`/`REFRESH_TOKEN_*` codes.
- For network/timeout/5xx, keep the session, show a retry banner, and use cached profile data if available.
- Distinguish “unauthenticated” from “temporarily unreachable” in the router guard.
**Acceptance:** airplane mode at launch keeps the user signed in and shows an offline state; a 500 from `/auth/me` does not log out.

### P0-9 · Debug logs expose bearer tokens and passwords

**Evidence:** `di.dart:80-91` adds `LogInterceptor(requestHeader: true, requestBody: true, responseBody: true)` under `kDebugMode`.
**Impact:** Login/register bodies (email + password) and `Authorization: Bearer …` headers are printed to console/logcat, where they can be captured by crash tools, screen recordings, or shared logs.
**Fix:**
- Remove header/body logging for auth endpoints; redact `Authorization`, `password`, `newPassword`, `currentPassword`, `refreshToken`, `idToken`.
- Prefer a custom `LoggingInterceptor` with allow-listed paths and a compile-time flag.
**Acceptance:** a debug login prints no credentials or tokens; a grep of logs for `Bearer`/`password` is clean.

### P0-10 · Password change leaves existing sessions valid

**Evidence:** `security_screen.dart` shows “Please sign in again” after a successful change, but `UserViewModel.changePassword` only updates state; there is no logout, no token revoke, and no server call to invalidate other sessions.
**Impact:** A stolen refresh token remains usable after the victim changes their password — a false sense of security.
**Fix:** call `POST /auth/logout` (or a dedicated `revoke-all` endpoint) with the current refresh token, clear secure storage, and navigate to `/login`. If the backend cannot revoke all sessions, document the limitation and add a “sign out other devices” feature.
**Acceptance:** after a password change, the old refresh token is rejected by the API; the app returns to login.

---

## 6. Issues — P1 functional defects

| ID | Defect | Evidence | Fix |
|---|---|---|---|
| P1-1 | **Add Maintenance ignores its `carId` route param** and relies on the shared VM's last bound car. | `app_routes.dart:213-215` passes `carId`; `add_maintenance_screen.dart` never reads `widget.carId`; `MaintenanceViewModel._carId` is only set by `loadRecords`/`bindCar`. | Pass `carId` explicitly into `CreateMaintenanceRequest`/the use case, or call `bindCar(widget.carId)` in `initState` (and validate non-empty). Add a test for a cold deep link. |
| P1-2 | **Add Car never collects color or engine.** Controllers exist but no fields render; both are sent empty. | `add_car_screen.dart:27-31` (controllers), `:425-429` (sent); no `AppTextField` bound to them. `_engineController` is only filled by catalog prefill. | Add color picker/name and engine fields, or stop sending empty values and let the catalog/VIN fill them. Validate required fields. |
| P1-3 | **Settings overwrite server preferences with defaults.** | `settings_screen.dart:19-21` defaults (`en`/`km`/`TND`); `:27-36` only initializes if `userVM.user != null` at first frame; `:277-281` sends the full object. | Initialize from a loading state; disable the screen until prefs load; send a partial PATCH or diff; re-read after save. |
| P1-4 | **Preferences are stored but never applied.** | `formatCurrency(record.cost)` (`maintenance_detail_screen.dart:235`, `maintenance_screen.dart:281`) and `formatMileage(car.mileage)` (`car_detail_screen.dart:330`, `maintenance_screen.dart:166`) pass no `currencyCode`/`distanceUnit`. `garage_screen.dart:415` hardcodes `'km'`. | Add a `PreferencesScope`/extension (`context.prefs`) and pass locale/unit/currency to every formatter. Add widget tests for `mi`/`EUR`. |
| P1-5 | **Parts editor always stamps `replacedAt = now`.** | `health_screen.dart:320` (`_replacedAt ?? DateTime.now()`), even for `original`/`worn`/`damaged` or when only notes change. | Make the date optional per status; show a date picker; send `null` for non-replacement statuses; validate mileage ≥ 0. |
| P1-6 | **Health score is misleading.** | `formatters.dart:223-242`: empty list → `100`; `replaced`/`serviced` subtract 2. `health_screen` renders this without an empty state. | Return `null`/“No data” for empty; define a documented scoring model (replaced parts should not lower health); unit-test it. |
| P1-7 | **Health screen hides API errors.** | `health_screen.dart` only branches on `isLoading && parts.isEmpty`; on failure `parts` is empty → “No parts tracked”. | Add `error != null && parts.isEmpty` → `ErrorState` + retry; show a stale-data banner when parts exist. |
| P1-8 | **`isMaintenanceDue` divides by zero.** | `car.dart:118-119` — no `serviceInterval <= 0` guard (unlike `serviceProgress`). | Guard the interval; also **use** these getters in the garage card (currently dead code). |
| P1-9 | **Service progress is computed from the record, not the car.** | `maintenance_screen.dart:550-556` uses `record.mileage / record.nextServiceMileage`; the car's current mileage is ignored. | Pass the car's mileage into the progress calculation; recompute as mileage changes. |
| P1-10 | **Duplicate fetch + nested Scaffold/AppBar in Car Detail.** | `car_detail_screen.dart:32-33` loads maintenance, then the Services tab embeds `MaintenanceScreen(carId: …)`, whose `initState` (`maintenance_screen.dart:30-36`) loads again and renders its own `Scaffold`/`AppBar`/`TabBar`. | Extract a body-only maintenance widget; load once in Car Detail or let the child own it, not both. |
| P1-11 | **Upcoming tab breaks on deep links.** | `maintenance_screen.dart` `_UpcomingTab` resolves the car from `garageVM.cars`; `CarDetail.getCar()` only sets `selectedCar` and does not add to the list. A direct `/garage/car/:id` → `/services` flow can produce a null car and mark everything overdue. | Resolve via `selectedCar` fallback, or pass the `Car`/mileage into the tab; ensure `loadCars` runs on shell entry. |
| P1-12 | **VIN decode discards everything except the VIN.** | `vin_decode_screen.dart:130` (`context.pop(result.vin)`); Add Car only fills the VIN field. README claims make/model/year/engine prefill. | Return a `VinDecodeResult`/`CarFormPrefill`; fill make/model/year/engine/fuel/transmission; let the user review before saving. |
| P1-13 | **VIN camera scan is a no-op.** | `vin_decode_screen.dart` `_scanVin` shows a “not available” message. | Add `mobile_scanner`, camera permission strings, a scan overlay, and a manual fallback; test on both platforms. |
| P1-14 | **Login enforces the full password policy.** | `login_screen.dart:139` uses `Validators.password` (8+, upper/lower/digit/special). | Login should require only non-empty; keep the policy for register/reset. Existing users with legacy passwords must be able to sign in. |
| P1-15 | **Car edit and copy actions are dead.** | `car_detail_screen.dart` menu “Edit Vehicle” and copy rows have empty callbacks; no edit screen/route exists. | Build `/garage/car/:id/edit` (reuse the Add Car form), implement clipboard copy with feedback, or remove the affordances. |
| P1-16 | **Maintenance delete is missing.** | `DeleteMaintenanceUseCase` + `MaintenanceApi.delete` exist; no UI action in list/detail. | Add a destructive action with confirmation; update the list and pop the detail. |
| P1-17 | **Maintenance category cannot be set on create.** | `add_maintenance_screen.dart:25` controller; `:407` sends it; no field in the form (only the edit screen has one at `:473`). | Add the field (or remove the controller and send `null` consistently). |
| P1-18 | **Profile has dead/fake items.** | `profile_screen.dart:258-260` “Personal Info” `onTap: () {}`; `:289-291` “Help Center” no-op; avatar TODO `:305-309`; About sheet hardcodes “Production / Connected” and version `1.0.0`. | Build the edit-profile screen and avatar upload; remove or implement Help; read `package_info_plus` for version and `ApiConfig` for environment; never show a fake “Connected”. |
| P1-19 | **Security screen shares one error across two forms.** | `security_screen.dart` watches `userVM.error`; an email-change error renders under the password form (and vice versa). | Separate error state per form, or clear on tab/field focus; use `fieldErrors` for inline messages. |
| P1-20 | **Changing email/password does not refresh the auth user.** | `UserViewModel` updates its own `_user`; `AuthViewModel._user` remains stale. Profile reads `UserViewModel`, but any other consumer of `authVM.user` sees old data. | Single source of truth for the current user (one `SessionController`), or sync both after mutations. |
| P1-21 | **Status badges print raw values.** | `empty_state.dart:183-188` default returns `status`; `catalog_screen.dart:719` uses `StatusBadge(status: config.market)` (e.g. `passenger`), `profile_screen.dart:209` uses `authProvider` (`local`/`google`). | Map only known statuses; for market/provider use a neutral label or a dedicated widget; localize via slang. |
| P1-22 | **Catalog picker keeps a stale make filter.** | `catalog_viewmodel.dart:388-399` clears `_modelQuery` but **not `_makeQuery`**; `catalog_screen.dart:35` calls `clearSelection()` in picker mode, so the list can be filtered while the search box is empty. | Clear `_makeQuery` too; add a VM test for picker reset. |
| P1-23 | **Catalog sub-tab errors are swallowed.** | `_ConfigurationsList`/`_EnginesList`/`_TransmissionsList` show empty states, not `catalogVM.error`; shared `isLoading` can hide a still-running request. | Add per-section error/loading state or one `AsyncValue` per request; show retry. |
| P1-24 | **Stale catalog data during year changes.** | `loadEngines`/`loadTransmissions` do not clear the old lists before fetching. | Clear before fetch or key results by `make/model/year`; ignore out-of-order responses. |
| P1-25 | **Maintenance list hides refresh failures.** | `MaintenanceViewModel.loadRecords` keeps old records on error; UI shows the list without an error. | Show a non-blocking error banner/SnackBar with retry when `error != null`. |
| P1-26 | **Garage race between `loadCars` and `getCar`.** | Both toggle the same `_isLoading`; a fast `getCar` can set `_selectedCar` while `loadCars` later replaces `_cars`. | Add request generation counters or split state; reconcile `_selectedCar` after list updates. |
| P1-27 | **Locale is not synced from server on login.** | `auth_viewmodel.login()` sets user/tokens but never calls `LocaleController.setLocale(user.preferences.language)`; `register_screen` does. | Apply server prefs after login/auto-login; persist; fall back to device locale. |
| P1-28 | **Error mapping loses validation details.** | `api_exception.dart` `_fromStatusCode` handles 401/403/404/409/429/5xx but not 400/422; non-standard bodies become “unknown”. | Map 400/422 to `validationError` and parse `details`/`errors`; add tests for both envelope shapes. |
| P1-29 | **Email validator is too strict and too loose.** | `formatters.dart:266-268` regex allows `a..b@x.com` and rejects TLDs longer than 4 chars (`.technology`, `.museum`). | Use a pragmatic RFC-ish regex or the backend as the source of truth; add test cases. |
| P1-30 | **Google errors leak internals.** | `auth_viewmodel.dart:160-168` sets `message: 'Google sign-in failed: $e'`. | Map known `PlatformException` codes to localized messages; log the raw error only. |
| P1-31 | **Avatar/car images have no error handling.** | `profile_screen.dart:152-153` and `car_detail_screen.dart` use `NetworkImage` without `errorBuilder`; no caching package. | Use `cached_network_image` with placeholder/error; add a fallback initials avatar. |
| P1-32 | **Android backup may break secure storage.** | `AndroidManifest.xml` does not set `android:allowBackup="false"`; `flutter_secure_storage` on Android warns about Auto Backup restoring encrypted prefs without the key. | Set `allowBackup=false` or exclude the secure prefs file from backup; test restore. |
| P1-33 | **Password reset deep link is not wired.** | `app_routes.dart:145-153` accepts `?token=`, but there are no `intent-filter`/`associated-domains` entries. | Add App Links/Universal Links, verify with `adb shell am start` and Safari; fall back to a web reset page. |

---

## 7. Issues — P2 quality, UX, and scale

| ID | Issue | Evidence | Recommended action |
|---|---|---|---|
| P2-1 | **Hundreds of hardcoded English strings** despite full i18n. Examples: “Select Vehicle”, “Health”, “Fuel Type”, “Service Progress”, “Next:”, “No maintenance records”, “Verified”, “Personal Info”, “Help Center”, “Active Sessions”, “Environment: Production”, “Server Status: Connected”, all validator messages, `Car.fuelLabel`/`statusLabel`. | Search views for string literals; `validators.dart`, `formatters.dart`, `empty_state.dart`. | Move everything to slang namespaces; add a lint/CI check for user-facing literals. |
| P2-2 | **Two localization APIs.** | `context.t` in most widgets, bare global `t` in catalog list builders. | Standardize on `context.t`; ban global `t` in views. |
| P2-3 | **Very large screen files.** | `catalog_screen.dart` ~931 lines, `maintenance_detail_screen.dart` ~998, `car_detail_screen.dart` ~630, `maintenance_screen.dart` ~556, `garage_screen.dart` ~499. | Split into `widgets/` per feature; keep screens as composition + navigation. |
| P2-4 | **Stringly-typed domain.** | Statuses/types are `String`; `Map<String,dynamic>` in health/silhouette. | Introduce enums + `@JsonValue` converters; typed `PartCondition` models. |
| P2-5 | **Unbounded staggered animation.** | Garage cards use `index * 90 ms` delay; 20 cars → 1.8 s before the last card appears. | Cap the stagger (e.g. first 8 items) or animate only on first paint. |
| P2-6 | **Tab labels do not update on locale change.** | `car_detail_screen.dart` `SliverPersistentHeaderDelegate.shouldRebuild => false`. | Return `true` when locale/theme changes, or rebuild on `didChangeDependencies`. |
| P2-7 | **No pagination.** | Cars, maintenance, and catalog lists load everything. | Add `page`/`limit` + infinite scroll; server contract permitting. |
| P2-8 | **No offline support.** | Every screen refetches; no cache/DB; offline logs out. | Add Drift/Isar cache for cars/records/catalog; queue mutations; show sync state. |
| P2-9 | **No image caching.** | `NetworkImage` refetches on rebuild. | Add `cached_network_image`. |
| P2-10 | **Accessibility not audited.** | Fixed heights, small muted text, no `Semantics` labels, no dynamic-type tests, color-only status cues. | Run TalkBack/VoiceOver; test 200 % text scale; add labels and contrast checks. |
| P2-11 | **RTL not audited.** | Directional icons, `EdgeInsets.only(left/right)`, `Alignment.topRight` (onboarding skip), arrows. | Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `matchTextDirection`; add Arabic screenshots/goldens. |
| P2-12 | **Placeholder visual assets.** | `assets/lottie/*.json` are 800-byte circles; `assets/images/` empty; default icon. | Commission/design real onboarding art and branding, or remove Lottie. |
| P2-13 | **README is corrupted and overclaims.** | Mixed encoding/NULs; “edit vehicles”, “per-car photos”, “service due indicator”, “pre-filled automatically”, “edit profile and avatar” are not true. | Re-encode UTF-8; add a feature-status table matching reality. |
| P2-14 | **Stale analyzer output committed.** | `analyze_output.txt` 673 KB. | Delete + `.gitignore`. |
| P2-15 | **Unused dependencies.** | `flutter_svg`, `url_launcher`, `path` have no imports. | Remove; audit with `flutter pub deps --style=compact`. |
| P2-16 | **No CI.** | No `.github/workflows`, no GitLab CI. | Add analyze/format/test/build matrix on PR + main. |
| P2-17 | **Test coverage is narrow.** | 52 tests, all pure logic + one smoke test; no auth, interceptor, repository, or screen tests. | See §12. |
| P2-18 | **No observability.** | No Sentry/Firebase Crashlytics, no analytics, no structured logs. | Add crash reporting + privacy-respecting analytics; breadcrumbs for auth/refresh. |
| P2-19 | **No retry/backoff.** | One-shot requests. | Retry idempotent GETs with exponential backoff + jitter; respect `Retry-After`. |
| P2-20 | **No request cancellation.** | Async VM calls can complete after dispose and call `notifyListeners()`. | Track `CancelableOperation`/generation IDs; check `mounted`/`hasListeners`. |
| P2-21 | **No 404/error route.** | GoRouter has no `errorBuilder`. | Add a friendly “page not found” + home action. |
| P2-22 | **No `CHANGELOG`/`CONTRIBUTING`.** | README has a short contributing section only. | Add both; document codegen and release steps. |
| P2-23 | **Premature 1.0.0.** | `pubspec.yaml:5`. | Use `0.9.0+…` until store submission. |
| P2-24 | **Validators are English-only.** | `validators.dart` returns literal English. | Return slang keys or localize at the call site. |
| P2-25 | **Generated files checked in without a check.** | `*.g.dart`, `strings_*.g.dart`, `assets.gen.dart`. | Keep them (CI-friendly), but add a “generated code is up to date” CI job (`build_runner build --delete-conflicting-outputs` + `git diff --exit-code`). |
| P2-26 | **No format gate.** | No `dart format --set-exit-if-changed` in CI. | Add it. |
| P2-27 | **`PrefsService` static + registered.** | `di.dart` registers it; all calls are static. | Make it an injectable interface (`PreferencesStore`) with a fake for tests. |
| P2-28 | **Duplicate user state.** | `AuthViewModel._user` and `UserViewModel._user`. | One `SessionController`/`CurrentUser` source of truth. |
| P2-29 | **`flutter_secure_storage` has no migration story.** | No `migrateOnAlgorithmChange`/backup exclusion. | Document and test upgrade paths; set `allowBackup=false`. |
| P2-30 | **No rate limiting / abuse handling.** | Login/forgot-password can be spammed. | Add client-side cooldown + server `429` handling with `Retry-After`. |

---

## 8. Issues — P3 enhancements

- Maintenance attachments (receipts/photos) and PDF export.
- Service reminders via local notifications + push.
- Fuel log and cost analytics dashboard.
- Document vault (insurance, registration, inspection) with expiry reminders.
- Multi-vehicle comparison and cost-per-km.
- OBD-II/telemetry integration.
- Family/team sharing with roles.
- System light/dark mode and high-contrast theme.
- Biometric app lock.
- Tablet/web layouts.
- “Sign out other devices” / session list.
- In-app help/FAQ and support chat.
- Data export/delete account (GDPR).
- Vehicle recall lookup by VIN.
- Marketplace for parts/service providers.

---

## 9. What is done well

1. **A real composition root.** `di.dart` is readable and centralized; swapping a fake repository is straightforward.
2. **Typed error handling.** `Result<T>` + `ApiException` + `FieldIssue` is better than throwing raw `DioException`s into widgets.
3. **Design tokens.** `racing_theme.dart` centralizes palette, schemes, typography, spacing, radii, and motion; screens rarely hardcode colors.
4. **Localization infrastructure.** slang namespaces, deferred locales, RTL, 747 strings — a strong foundation.
5. **Route guard and shell.** The auth redirect and persistent bottom nav are clean, with a single `MainShell`.
6. **Model generation.** `json_serializable` + `Equatable` gives predictable parsing and value equality.
7. **Testing instincts.** The 52 tests target pure logic (VIN parsing, catalog selection, search, loading flags) — exactly where unit tests pay off first.
8. **Documentation in code.** Many non-obvious decisions are explained in doc comments (e.g., `serviceProgress` clamping, why `clearSelection` exists).
9. **Analyzer hygiene.** Zero issues on a strict lint set is not accidental.
10. **Error/localization glue.** `localizeApiError` and `ErrorFeedback` show a coherent approach to server errors.

---

## 10. Badly managed aspects

### 10.1 “UI-first” feature delivery without a definition of done

Several headline features exist as **screens and buttons with no behaviour**: VIN scan, car edit, copy, avatar upload, personal info, help center, active sessions, vehicle specs. This is the single biggest management problem: the demo looks complete, so the remaining work is invisible to stakeholders. **Fix:** every feature gets an acceptance test (manual or automated) before it is marked done; no dead buttons in `main`.

### 10.2 Environment and release engineering left to the end

The app has an `ENV` switch, but the default is a LAN IP, release signing is debug, cleartext is global, and there are no flavors or store assets. **Fix:** treat environment/release as Phase 0, not “later”. A build you cannot ship is a prototype.

### 10.3 State ownership is implicit

Root-scoped VMs + local screen state + GetIt factories create three competing sources of truth. Nobody can answer “who owns `_carId`?” or “why did this spinner disappear?” without tracing. **Fix:** define a state model per feature (screen-scoped `ChangeNotifier`/`Cubit` + explicit `carId` parameters); never rely on “the last loaded car”.

### 10.4 Error handling is optimistic

The happy path is polished; failure paths are inconsistent: some screens show `ErrorState`, some show empty states, some hide errors when stale data exists, and auth treats every failure as “logged out”. **Fix:** one error policy: retryable vs. terminal, inline vs. banner, stale-data banner, and a single `ErrorMapper`.

### 10.5 Security is treated as “use secure storage”

Secure storage is necessary but not sufficient. Refresh races, offline logout, debug log leakage, no session revoke, cleartext, and backup behaviour are all part of the auth threat model. **Fix:** a short threat model + checklist before beta.

### 10.6 Documentation drift

The README is the product’s contract, and it currently promises edit vehicle, photos, service-due indicator, VIN prefill, profile editing, and Google Sign-In. It also has a corrupted encoding. **Fix:** generate a feature-status table from the issue tracker; review README in every release PR.

### 10.7 No automated quality gate

A clean analyze run today is a snapshot; nothing prevents tomorrow’s PR from breaking it. **Fix:** CI on every PR: `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test --coverage`, build debug APK, and (later) integration tests.

### 10.8 Localization is “done” at the framework level, not the product level

The infrastructure is excellent, but user-facing English literals remain in validators, badges, dialogs, and formatters. **Fix:** a localization lint + a translation review step for every PR.

### 10.9 Dependency and asset hygiene

Unused packages, empty asset directories, placeholder Lottie files, and a default app icon signal that the “last 10 %” was never scheduled. **Fix:** a release checklist that includes dependency audit and asset review.

### 10.10 Single-commit history

There is no way to bisect a regression, review a design decision, or revert a feature. **Fix:** small commits, PRs, protected main, tags per release.

---

## 11. Completion plan

Assumption: **one senior Flutter engineer** (or two mid-level engineers) with backend access. Durations are indicative; parallelize where possible.

### Phase 0 — Release guardrails (3–5 days)

**Goal:** a build that can safely reach a staging server and be installed by a tester.

| # | Task | Acceptance |
|---|---|---|
| 0.1 | Environment config: `AppConfig` with `dev/staging/prod`, fail-fast in release, `--dart-define` docs, flavors | Release build without defines refuses to start; staging build hits staging |
| 0.2 | HTTPS-only + Android network security config + iOS ATS debug exception | Release rejects HTTP; debug reaches dev server on Android/iOS |
| 0.3 | Release signing, final IDs, icons, splash, display name | Signed AAB/IPA installs and shows Autivo branding |
| 0.4 | Google Sign-In platform setup + `GoogleAuthService` abstraction | Sign-in works on clean Android/iOS devices; cancel is silent |
| 0.5 | iOS photo/camera permission strings | Image picker opens without crash |
| 0.6 | Remove `analyze_output.txt`; fix README encoding + feature claims | Repo clean; README matches reality |
| 0.7 | CI: format, analyze, test, build debug APK | Red CI blocks merge |
| 0.8 | Crash reporting (Sentry/Firebase) + environment tag | A test crash appears with environment/version |

### Phase 1 — Fix broken flows (2 weeks)

**Goal:** every existing button does something correct, or is removed.

| # | Task | Acceptance |
|---|---|---|
| 1.1 | Auth hardening: single-flight refresh, offline-safe `loadUser`, password-change revoke, redacted logs, Google error mapping | Parallel-401 test passes; airplane mode keeps session; logs contain no secrets |
| 1.2 | `carId` correctness: explicit param through Add/Edit Maintenance; remove global `_carId` reliance | Cold deep link to `/services/add?carId=X` creates on X |
| 1.3 | Media pipeline: upload endpoint/service, compression, car photo, avatar, cached display | Photo survives reinstall/second device; no local paths |
| 1.4 | Add/Edit Car: color + engine fields, validation, edit route, copy actions, status lifecycle | Create → edit → see changes → status change reflected in garage |
| 1.5 | VIN: return full decode, prefill Add Car, camera scan (mobile_scanner) | Scan/text → form filled → save |
| 1.6 | Settings: load-before-edit, partial PATCH, apply unit/currency/locale everywhere | Switch to `mi`/`EUR` → all screens update; no defaults overwrite |
| 1.7 | Parts health: date picker, status-aware fields, delete, error state, score rules | Edit each status; delete a part; API failure shows retry |
| 1.8 | Maintenance: delete, progress from car mileage, error banner, remove nested Scaffold | Delete works; overdue correct after mileage update; one AppBar |
| 1.9 | Profile: edit screen, avatar, remove fake technical info, real version | Name/avatar persist; About shows real version/env |
| 1.10 | Security: per-form errors, revoke + re-login, sessions placeholder removed or implemented | Email error does not appear under password; re-login required |
| 1.11 | Badges/enums: map known statuses, neutral fallback, localized labels | No raw `passenger`/`google` pills |
| 1.12 | Deep links: App Links + Universal Links for reset password | Email link opens the app on both platforms |

### Phase 2 — Complete missing product features (3–4 weeks)

| # | Task | Acceptance |
|---|---|---|
| 2.1 | Vehicle specs UI (EPA class/MPG/body/drive) from the existing API | Specs tab shows real data with loading/error/empty states |
| 2.2 | Service reminders: local notifications + optional push | Reminder fires at `nextServiceMileage`/date; deep links to the car |
| 2.3 | Offline-first cache (Drift/Isar) for cars, records, parts, catalog | Read-only offline; queued mutations sync with conflict handling |
| 2.4 | Pagination + pull-to-refresh + search/sort for large lists | 100+ cars/records scroll smoothly; server pagination honored |
| 2.5 | Maintenance attachments + receipt gallery | Add/view/delete a receipt; upload progress/retry |
| 2.6 | Sessions / “sign out other devices” | List and revoke sessions if backend supports it |
| 2.7 | Help center / FAQ / support contact | Real content or remove the tile |
| 2.8 | Analytics + funnel events (privacy-reviewed) | Key flows measurable; consent respected |
| 2.9 | Arabic/RTL + accessibility pass | Arabic screenshots; TalkBack/VoiceOver; 200 % text scale |
| 2.10 | Performance: image cache, list virtualization, startup budget | Cold start < 2 s on a mid-range device; no jank in lists |

### Phase 3 — Hardening and release (2 weeks)

- Test pyramid completion (see §12), coverage gate.
- Golden tests for the three themes + Arabic.
- Integration tests: login → add car → add maintenance → health update.
- Security review: token lifecycle, deep-link validation, input validation, PII in logs, backup.
- Store assets: icon, screenshots, description, privacy policy, data-safety form.
- Beta via TestFlight / Play internal testing; crash-free session target ≥ 99 %.
- Release runbook: version bump, changelog, tag, signed build, smoke test.

### Phase 4 — Post-launch (ongoing)

- Monitor crash-free sessions, auth failures, API latency.
- Close the loop on user feedback; prioritize roadmap items (fuel analytics, documents, sharing).
- Quarterly dependency/security updates.

### Suggested timeline

| Week | Focus |
|---|---|
| 1 | Phase 0 (guardrails, CI, signing, Google/iOS config) |
| 2–3 | Phase 1 auth, carId, media, add/edit car |
| 4 | Phase 1 settings, health, maintenance, profile, security, deep links |
| 5–6 | Phase 2 specs, reminders, offline cache |
| 7 | Phase 2 pagination, attachments, sessions, a11y/RTL |
| 8 | Phase 3 tests, performance, store assets, beta |

---

## 12. Testing strategy

### 12.1 Current state

- 52 tests, all passing.
- Pure logic: VIN parsing, catalog selection/prefill, catalog VM search/year/loading, labels.
- One smoke test (`widget_test.dart`).
- No tests for auth, the interceptor, repositories, formatters (health/currency), settings, or screens.

### 12.2 Target pyramid

| Layer | What to test | Tools | Target |
|---|---|---|---|
| Unit | Validators, formatters, enums, health score, `Car.isMaintenanceDue`, `ApiException` mapping, `VinDecodeResult` | `flutter_test` | 90 % of pure logic |
| Unit (async) | `AuthInterceptor` single-flight refresh, timeout/401/refresh-failure paths, repository parsing | `DioAdapter`/`http_mock_adapter` | 80 % of network layer |
| ViewModel | Each VM: success, failure, stale-data, race (two calls), disposal | Fake use cases/repositories | 80 % of VMs |
| Widget | Login validation, Add Car form, settings partial update, health editor, empty/error states | `pumpWidget` + fakes | Key screens |
| Golden | 3 themes × key screens; Arabic RTL | `matchesGoldenFile` | 10–15 goldens |
| Integration | Login → add car → add maintenance → health; token expiry; offline | `integration_test` | 5 critical journeys |
| Contract | Response envelopes, error shapes, field errors | Recorded fixtures / OpenAPI | Every endpoint |

### 12.3 CI pipeline

```yaml
# .github/workflows/ci.yml (sketch)
on: [pull_request, push]
jobs:
  quality:
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: dart format --output=none --set-exit-if-changed .
      - run: flutter analyze
      - run: flutter test --coverage
      - run: flutter build apk --debug
  generated-code:
    steps:
      - run: dart run build_runner build --delete-conflicting-outputs
      - run: dart run slang
      - run: git diff --exit-code
```

Add a coverage threshold (start at 40 %, ratchet to 70 % for `core`/`domain`/`presentation/viewmodels`).

---

## 13. Release checklist

### Configuration
- [ ] `ENV=prod` and `API_BASE_URL=https://…` resolved; release fails on dev/HTTP.
- [ ] Android network security config; `usesCleartextTraffic` removed from main.
- [ ] iOS ATS: HTTPS only (debug exception documented).
- [ ] Google Sign-In Android/iOS configured; SHA-1 for release.
- [ ] Photo/camera permission strings localized.

### Build
- [ ] Release keystore + `key.properties` (git-ignored).
- [ ] Final application ID / bundle ID / display name.
- [ ] Adaptive icon + splash + store screenshots.
- [ ] `--obfuscate --split-debug-info`; symbols uploaded to crash reporting.
- [ ] Version/build number bumped; changelog written.

### Functionality
- [ ] Login/register/forgot/reset/Google/logout.
- [ ] Add/edit/delete car; photo upload; VIN scan + prefill.
- [ ] Add/edit/delete maintenance; receipts; reminders.
- [ ] Parts update/delete; health score/legend; error states.
- [ ] Catalog browse + picker + specs.
- [ ] Profile edit/avatar; preferences applied everywhere.
- [ ] Password change revokes sessions.
- [ ] Offline launch keeps session; retry works.

### Quality
- [ ] `flutter analyze` clean; `flutter test` green; coverage threshold met.
- [ ] No secrets/PII in logs; no debug banner.
- [ ] RTL + 200 % text scale + TalkBack/VoiceOver.
- [ ] Cold start < 2 s; no jank in 100-item lists.
- [ ] Crash-free beta ≥ 99 %.

### Store
- [ ] Privacy policy + data safety form.
- [ ] Age rating/content.
- [ ] Support URL/email.
- [ ] TestFlight/Play internal rollout; rollback plan.

---

## 14. Risk register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Release points at dev server | High | Critical | Fail-fast config + flavors + release checklist |
| Auth refresh race causes mass 401s | High | High | Single-flight refresh + tests |
| Offline users logged out | High | High | Only clear on 401/403; offline banner |
| Google Sign-In fails at demo | High | High | Configure both platforms or hide the button |
| Photo upload corrupts data | High | High | Media service + URL; never send local paths |
| iOS picker crash | High | High | Add permission strings |
| Cleartext traffic in production | Medium | High | Remove from main; release-only HTTPS |
| Password change leaves tokens valid | Medium | High | Revoke + re-login |
| Backend contract drift | Medium | High | OpenAPI/contract tests; version the API |
| State races in shared VMs | High | Medium | Screen-scoped state + request IDs |
| Translation gaps in FR/AR | High | Medium | Localization lint + review |
| No crash visibility | High | Medium | Add crash reporting before beta |
| Large files slow delivery | Medium | Medium | Split widgets; enforce review size |
| Dependency/security drift | Medium | Medium | Dependabot + quarterly audit |

---

## 15. Quick wins, in order

1. **Delete `analyze_output.txt`** and add it to `.gitignore` (5 min).
2. **Re-encode `README.md` as UTF-8** and mark unimplemented features as roadmap (30 min).
3. **Fail-fast release config**: reject `ENV=dev` / HTTP in `kReleaseMode` (1 h).
4. **Remove global cleartext**; add debug-only network security config (2 h).
5. **Redact auth logs** in `LogInterceptor` (1 h).
6. **Fix `loadUser`**: clear auth only on 401/403 (1 h).
7. **Fix `bindCar` in Add Maintenance** (30 min).
8. **Apply preferences to `formatMileage`/`formatCurrency`** via a context extension (3 h).
9. **Always show `partVM.error`** on the health screen (1 h).
10. **Stop sending `replacedAt: now`** for non-replacement statuses (1 h).
11. **Add `errorBuilder` to all `NetworkImage`s** (1 h).
12. **Add CI** with format/analyze/test (2 h).
13. **Remove unused deps** (`flutter_svg`, `url_launcher`, `path`) (15 min).
14. **Clear `_makeQuery` in `clearSelection`** (15 min).
15. **Add a `404` route** (30 min).

---

## 16. Appendix — hotspots, routes, dependencies

### 16.1 Largest files (split candidates)

| File | Lines | Suggested split |
|---|---:|---|
| `presentation/views/services/maintenance_detail_screen.dart` | ~998 | `maintenance_form.dart`, `maintenance_summary.dart`, `parts_selector.dart` |
| `presentation/views/catalog/catalog_screen.dart` | ~931 | `makes_tab.dart`, `models_tab.dart`, `specs_tab.dart`, `year_sheet.dart` |
| `presentation/views/garage/car_detail_screen.dart` | ~630 | `overview_tab.dart`, `services_tab.dart`, `parts_tab.dart` |
| `presentation/views/services/maintenance_screen.dart` | ~556 | `records_tab.dart`, `upcoming_tab.dart`, `record_card.dart` |
| `presentation/views/garage/garage_screen.dart` | ~499 | `garage_hero.dart`, `car_card.dart`, `garage_empty.dart` |
| `presentation/views/health/health_screen.dart` | ~433 | `health_header.dart`, `part_editor_sheet.dart`, `part_list.dart` |
| `presentation/views/profile/profile_screen.dart` | ~459 | `profile_header.dart`, `profile_menu.dart`, `about_sheet.dart` |
| `presentation/views/garage/add_car_screen.dart` | ~450 | `car_form_fields.dart`, `catalog_prefill_banner.dart` |
| `presentation/views/services/add_maintenance_screen.dart` | ~407 | `maintenance_form.dart`, `parts_picker.dart` |

### 16.2 Route map

| Path | Screen | Notes |
|---|---|---|
| `/splash` | `SplashScreen` | Bootstrap; exempt from guard |
| `/onboarding` | `OnboardingScreen` | Guest only |
| `/login`, `/register` | Auth | Guest only |
| `/forgot-password` | `ForgotPasswordScreen` | Guest only |
| `/reset-password?token=` | `ResetPasswordScreen` | Guest only; no deep link |
| `/` | `GarageScreen` | Shell tab |
| `/garage` | `GarageScreen` | Duplicate of `/` |
| `/garage/add` | `AddCarScreen` | Picker returns selection |
| `/garage/vin-decode` | `VinDecodeScreen` | Returns VIN only |
| `/garage/car/:id` | `CarDetailScreen` | Tabs: overview/services/parts |
| `/health?carId=` | `HealthScreen` | Shell but not a tab |
| `/services` | `MaintenanceScreen` | Optional car selector |
| `/services/add?carId=` | `AddMaintenanceScreen` | **carId ignored** |
| `/services/:id?carId=` | `MaintenanceDetailScreen` | `bindCar(widget.carId)` |
| `/catalog` | `CatalogScreen` | Browse |
| `/catalog/picker` | `CatalogScreen(pickerMode: true)` | Pops a selection |
| `/profile` | `ProfileScreen` | |
| `/profile/settings` | `SettingsScreen` | |
| `/profile/security` | `SecurityScreen` | |

### 16.3 Dependency audit

**Used:** `dio`, `provider`, `get_it`, `go_router`, `flutter_secure_storage`, `shared_preferences`, `flutter_localizations`, `intl`, `slang`, `slang_flutter`, `google_sign_in`, `equatable`, `lottie`, `image_picker`, `json_annotation`, `flutter_gen_runner`, `build_runner`, `json_serializable`, `slang_build_runner`, `flutter_lints`.

**Unused in `lib/`:** `flutter_svg`, `url_launcher`, `path`.

**Missing for the roadmap:** `mobile_scanner` (VIN scan), `cached_network_image`, `package_info_plus` (real version), `flutter_local_notifications` (reminders), `drift`/`isar` (offline), `sentry_flutter`/`firebase_crashlytics`, `connectivity_plus`, `permission_handler`, `mocktail`/`http_mock_adapter` (tests), `golden_toolkit`.

### 16.4 Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart run slang
flutter analyze
flutter test
flutter run --dart-define=ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/v1
```

### 16.5 Assumptions and limits

- The backend repo/API spec is not available; endpoint shapes are inferred from the client.
- No emulator/device run, so layout/overflow/RTL/plugin behaviour is static-analysis-based.
- Effort estimates assume one senior engineer familiar with Flutter and the backend.
- “Done” means wired end-to-end and covered by at least one automated or manual acceptance test — not “screen exists”.

---

*End of report.*
