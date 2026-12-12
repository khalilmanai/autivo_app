# Autivo — Situation Report (SITREP)

| Field | Value |
|---|---|
| **Report date** | 2026-11-26 |
| **Repository** | `https://github.com/khalilmanai/autivo_app.git` |
| **Local path** | `C:\Users\khalil\Desktop\autivo` |
| **Branch** | `main` |
| **Head commit** | `f12b778` — "first commit" (1 commit total, clean tree) |
| **Toolchain** | Flutter 3.41.7 stable · Dart 3.11.5 |
| **Scope** | Flutter client only. The backend API is **not** in this repository. |
| **Detail reference** | `report.md` — full engineering review (697 lines, 2026-10-30) |

<div style="page-break-after: always;"></div>

## 1. Bottom line up front

The codebase is **healthy as software but unfinished as a product**. Static analysis is clean and all
tests pass, so the foundation is stable — but 10 release blockers remain open, and several headline
features shown in the UI are wired to no-op handlers.

| Dimension | Status | One-line assessment |
|---|---|---|
| Build & static analysis | GREEN | `flutter analyze` — 0 issues on a strict lint set |
| Automated tests | GREEN | 52/52 passing |
| Architecture | GREEN | Layered, single composition root, typed error model |
| Feature completeness | AMBER | Core CRUD works; VIN scan, photo upload, car edit do not |
| Release readiness | RED | Debug signing, dev LAN URL default, cleartext HTTP, no CI |
| Security | RED | Debug logs leak credentials; offline errors log users out |
| Documentation | RED | README corrupted + overclaims features that are not built |

**Verdict:** not release-ready. Estimated **~8 weeks** of work to store submission, front-loading
Phase 0 (release guardrails) and Phase 1 (broken flows). Full plan in `report.md` §11.

### Top 5 blockers

1. Release builds default to a developer's LAN IP with no fail-fast (`api_config.dart:3`).
2. Release is signed with **debug keys**; app ID, icon, and splash are template defaults.
3. Google Sign-In is not configured on either platform — the button cannot work.
4. Any network/5xx error during startup **logs the user out** (`auth_viewmodel.dart:195`).
5. Debug logs print `Authorization` headers and login passwords (`di.dart:84-85`).

<div style="page-break-after: always;"></div>

## 2. Verification log

Every claim in this report was re-verified against the working tree today, not copied from the
previous review.

| Check | Command | Result |
|---|---|---|
| Static analysis | `flutter analyze` | **No issues found** (84.3 s) |
| Unit + widget tests | `flutter test` | **52/52 passed** (3 s) |
| Working tree | `git status --short` | Clean of tracked changes; 2 untracked files (`report.md`, `test-output.txt`) |
| History | `git log --oneline` | 1 commit: `f12b778 first commit` |
| Remote | `git remote get-url origin` | `github.com/khalilmanai/autivo_app.git` |
| CI config | `.github/` | **Absent** — no pipeline exists |
| Device/emulator run | — | **Not performed** (static review + tests only) |
| Backend contract | — | **Not verifiable** — backend not in repo |

> Caveat: runtime layout, overflow, RTL behaviour, and plugin integration are inferred from code,
> not observed on a device.

<div style="page-break-after: always;"></div>

## 3. Project vital signs

| Metric | Value |
|---|---|
| Dart files under `lib/` | 133 |
| Non-generated lines of Dart | 15,301 |
| Generated code (checked in) | ~132 KB (`.g.dart`, `strings_*.g.dart`, `assets.gen.dart`) |
| Screens/views | 22 files under `presentation/views/` |
| ViewModels | 6 `ChangeNotifier`s + 2 controllers |
| Routes | 20 (`go_router`, tab destinations wrapped in a `ShellRoute`) |
| Test files / cases | 4 files / **52 cases** |
| Translation files | 24 (8 namespaces × 3 locales: `en`, `fr`, `ar`) |
| Direct dependencies | 17 third-party packages (+ Flutter SDK deps) |
| Tracked files | 235 (`lib/` 159, `ios/` 40, `android/` 19, `test/` 4) |
| Issue inventory | **10 P0 · 33 P1 · 30 P2 · 15 P3** |

### Architecture at a glance

```
presentation  ->  domain  <-  data
     |                |         |
   views          use cases   models (json_serializable)
   viewmodels     repo ifaces  datasources (Dio)
                                 |
                          core/network (Result<T>, ApiException, AuthInterceptor)
                          core/config (ENV / API_BASE_URL)
                          core/storage (secure + prefs)

di.dart          single GetIt composition root
app/routes       GoRouter + auth guard + ShellRoute
app/theme        design tokens (palette, type, spacing, motion)
```

**Strengths:** one composition root, interface-based repositories, typed `Result<T>` error model,
trilingual deferred localization, centralized design tokens, zero analyzer debt.

**Weaknesses:** `domain` imports `data` models (pragmatic, not strict Clean Architecture); VMs are
root-scoped singletons sharing one `isLoading`/`error` per feature; `AuthInterceptor` reaches into
`getIt<AuthViewModel>()` creating a hidden networking → presentation dependency.

<div style="page-break-after: always;"></div>

## 4. Feature status matrix

Legend: **DONE** = wired end-to-end · **PARTIAL** = works only on the happy path · **MISSING** = dead UI.

| Area | Feature | Status | Evidence |
|---|---|---|---|
| Auth | Splash + auto-login | DONE | `splash_screen.dart`, `tryAutoLogin()` |
| Auth | Login / register | DONE | Full forms; see P1-14 password policy |
| Auth | Forgot / reset password | PARTIAL | UI works; no App/Universal Links to open the token |
| Auth | Google Sign-In | PARTIAL | Call exists; no `google-services.json`, no `serverClientId` (`auth_viewmodel.dart:124`) |
| Auth | Logout | DONE | Confirm + API + local clear |
| Auth | Change email/password | PARTIAL | Works; no session revoke; one shared error state |
| Garage | Vehicle list | DONE | Skeletons, empty/error states, pull-to-refresh |
| Garage | Add vehicle | PARTIAL | `color`/`engine` controllers exist but **no fields render them** (`add_car_screen.dart:425`) |
| Garage | Vehicle detail | DONE | Hero header, overview/services/parts tabs |
| Garage | Edit vehicle | **MISSING** | Menu handler is an empty branch: `if (value == 'edit') { // Navigate to edit screen }` (`car_detail_screen.dart:175`) |
| Garage | Delete vehicle | DONE | Confirm + API + list update |
| Garage | Per-car photo | **MISSING** | Sends a local path `C:\...\IMG.jpg` as `image` (`add_car_screen.dart:431`) |
| Garage | Service-due indicator | **MISSING** | `Car.serviceProgress` / `isMaintenanceDue` never used by the garage UI (`car.dart:113,118`) |
| Garage | Search / sort / filter | MISSING | Not implemented |
| VIN | Manual 17-char decode | DONE | Validation + `POST /cars/decode-vin` |
| VIN | Camera scan | **MISSING** | `_scanVin` surfaces a "not available" hint |
| VIN | Decode → form prefill | **MISSING** | `context.pop(result.vin)` discards decoded data (`vin_decode_screen.dart:130`) |
| Services | Records per car + upcoming tab | DONE | Tabbed; upcoming assumes car already in list (P1-11) |
| Services | Add record | PARTIAL | `carId` declared but **never read** (`add_maintenance_screen.dart:11,13`) |
| Services | Detail / edit | DONE | Full edit form |
| Services | Delete record | **MISSING** | Use case + API exist; no UI action |
| Services | Category on create | **MISSING** | Controller sent (`:407`) but no field in the form |
| Health | Parts list + silhouette | DONE | Tappable zones, grouped list |
| Health | Update condition | PARTIAL | Always stamps `replacedAt = now`; no date picker |
| Health | Error state | PARTIAL | API failure renders as "no parts tracked" (only `EmptyState`, `health_screen.dart:104`) |
| Catalog | Makes / models / years | DONE | Accent-insensitive search, year sheet |
| Catalog | Configurations / engines / transmissions | DONE | Per-year data |
| Catalog | Vehicle specs (EPA/MPG) | **MISSING** | Model + use case + endpoint exist; no screen |
| Catalog | Picker for Add Car | PARTIAL | Stale make filter survives picker mode |
| Profile | View profile | DONE | Name, email, provider, verification |
| Profile | Edit name / avatar | **MISSING** | `// TODO: Upload avatar` (`profile_screen.dart:308`) |
| Settings | Language | DONE | Locale + server preference |
| Settings | Distance unit / currency | PARTIAL | Stored but never applied to formatting |
| Settings | Themes (White/Black/Night) | DONE | Local persistence, cached `ThemeData` |
| Platform | Deep links, offline, analytics, branding | MISSING | None configured |

<div style="page-break-after: always;"></div>

## 5. Open blockers (P0)

All ten were re-confirmed against source today.

| # | Blocker | Evidence (re-verified) | Impact |
|---|---|---|---|
| P0-1 | Dev LAN URL is the default; no fail-fast in release | `api_config.dart:3` `http://192.168.1.21:5000/api/v1`, default `ENV=dev` | A release build points at a developer's LAN and fails everywhere else |
| P0-2 | Cleartext HTTP enabled in the **main** manifest | `AndroidManifest.xml:7` `usesCleartextTraffic="true"` | Android accepts plaintext to any host in production; iOS ATS blocks the dev host |
| P0-3 | Google Sign-In unconfigured on both platforms | No `google-services.json`; `GoogleSignIn()` without `serverClientId` (`auth_viewmodel.dart:124`); no `CFBundleURLTypes` | Tapping the button throws a platform exception on device |
| P0-4 | Release signed with debug keys; template identity | `build.gradle.kts:37` `signingConfig = ...("debug")`, `:24` `com.autivo.autivo` | Cannot publish; rejected by both stores |
| P0-5 | Image/avatar upload not implemented; local paths sent | `add_car_screen.dart:431` `image: _imagePath`; `profile_screen.dart:308` TODO | Backend stores an unusable path — data corruption |
| P0-6 | iOS photo permission missing | `Info.plist` has only `NSAppTransportSecurity`; no `NSPhotoLibraryUsageDescription` | Image picker **crashes** on iOS |
| P0-7 | Concurrent 401s fail during token refresh | `auth_interceptor.dart:37` `if (401 && !_isRefreshing)` else `handler.next(err)` (`:66`) | Parallel loads show "session expired" while still logged in |
| P0-8 | Network/5xx errors log the user out | `auth_viewmodel.dart:195`, `:217` `_clearAuth()` on any failure | Airplane mode or a backend 500 destroys the session |
| P0-9 | Debug logs print tokens and passwords | `di.dart:84-85` `requestHeader: true, requestBody: true` | Credentials in logcat/console; leaks to crash tools |
| P0-10 | Password change does not revoke sessions | `user_viewmodel.dart:130-138` updates state only | A stolen refresh token survives a password change |

<div style="page-break-after: always;"></div>

## 6. Issue inventory

### P1 — functional defects (33 open)

Spot-checked today; all still present.

| ID | Defect | Evidence |
|---|---|---|
| P1-1 | Add Maintenance ignores its `carId` route param | Field declared, never read (`add_maintenance_screen.dart:11`) |
| P1-2 | Add Car never collects color or engine | Controllers bound to no field (`:27,:31`) |
| P1-3 | Settings overwrite server prefs with defaults | `en`/`km`/`TND` init at `:19-21` |
| P1-4 | Preferences stored but never applied | `formatMileage`/`formatCurrency` called without units (`maintenance_screen.dart:166,281`) |
| P1-8 | `isMaintenanceDue` divides by zero | `car.dart:118` no `serviceInterval <= 0` guard |
| P1-12 | VIN decode returns only the VIN string | `vin_decode_screen.dart:130` |
| P1-14 | Login enforces full password policy | `login_screen.dart:139` `Validators.password` |
| P1-15 | Car edit / copy actions are dead | `car_detail_screen.dart:175-176` empty branch |
| P1-16 | Maintenance delete missing from UI | Only chip removal exists; no record delete |
| P1-17 | Category cannot be set on create | Sent `:407`, no field |
| P1-22 | Catalog picker keeps stale make filter | `clearSelection()` skips `_makeQuery` |
| P1-27 | Locale not synced from server on login | No `setLocale` in `auth_viewmodel.dart` |

**Plus:** upcoming-tab deep-link breakage, duplicate fetch + nested Scaffold in Car Detail,
misleading health score (100 % when empty), shared security-screen error, duplicate user state,
raw status badges (`passenger`, `google`), swallowed catalog errors, `400/422` unmapped, strict
email regex, Google errors leaking internals, no image error handling, Android backup vs.
secure storage, unconfirmed password-reset deep link.

### P2 — quality, UX, scale (30 open)

Highest-leverage: hundreds of hardcoded English strings despite full i18n; two localization APIs
(`context.t` vs global `t`); screen files up to 917 lines; stringly-typed statuses; unbounded
staggered animation; no pagination, offline cache, or image caching; accessibility and RTL unaudited;
placeholder Lottie assets; no crash reporting; no retry/backoff or request cancellation; no `errorBuilder`
route; premature `1.0.0`; unused dependencies.

### P3 — enhancements (15 open)

Attachments/receipts, service reminders, fuel & expense analytics, document vault, multi-vehicle
comparison, OBD-II telemetry, family sharing, system light/dark, biometric lock, tablet/web layouts,
session list, help center, GDPR export/delete, VIN recall lookup, parts marketplace.

<div style="page-break-after: always;"></div>

## 7. Repository and artifact health

| Finding | Detail | Action |
|---|---|---|
| **README corrupted** | 14 NUL bytes appended at offset 9462 (a UTF-16LE fragment `# autivo_app`), plus mojibake — emoji and box-drawing glyphs are lost, rendering as literal `?` marks | Re-save as UTF-8 without BOM; strip the trailing fragment |
| **README overclaims** | Advertises "edit vehicles", "per-car photos", "service-due progress", VIN "pre-filled automatically", "edit profile and avatar" — all MISSING/PARTIAL per §4 | Add a status column; move unrealized items to Roadmap |
| **Stale artifact committed** | `analyze_output.txt` = **673,434 bytes** of old analyzer output | Delete; add to `.gitignore` (currently not covered) |
| **Review artifacts untracked** | `report.md`, `test-output.txt` untracked | Commit `report.md`; gitignore `test-output.txt` |
| **No CI** | `.github/` absent — nothing enforces analyze/test/format | GitHub Actions on PR + main |
| **Unused dependencies** | `flutter_svg`, `url_launcher`, `path` — **0 imports** in `lib/` | Remove or use |
| **Placeholder assets** | `assets/lottie/*.json` are 804–1040 byte circles; `assets/images/` empty; default launcher icon | Replace or drop Lottie |
| **Premature version** | `pubspec.yaml` says `1.0.0+1` pre-release | Use `0.x` until store submission |
| **Single-commit history** | No bisect, review trail, or tags | Small commits, conventional commits, protected `main` |

<div style="page-break-after: always;"></div>

## 8. Risk register

| # | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| R1 | Dev LAN URL ships in a production build | Medium | Critical | Fail-fast in `kReleaseMode`; env flavors (P0-1) |
| R2 | Credentials captured from debug logs | High | High | Redact `Authorization`/`password`; allow-listed logging (P0-9) |
| R3 | Users signed out on flaky networks | High | High | Clear auth only on `401/403/REFRESH_*` (P0-8) |
| R4 | Store rejection (debug signing, default icon, missing privacy policy) | High | High | Phase 0 signing + assets + privacy policy |
| R5 | iOS crash on photo pick (missing permission) | High | Medium | Add `NSPhotoLibraryUsageDescription` (P0-6) |
| R6 | Backend contract drift (no schema, no contract tests) | Medium | Medium | Record fixtures / publish OpenAPI |
| R7 | Stale README damages credibility | Certain (present) | Low | Re-encode and align with §4 |

---

## 9. Recommended next actions

Ordered by risk reduction per unit of effort.

| Order | Action | Effort | Closes |
|---|---|---|---|
| 1 | Re-save README as UTF-8, strip the NUL fragment, add feature-status column | 1 h | Doc drift |
| 2 | Delete `analyze_output.txt`, gitignore `*output*.txt`/`test-output.txt`, commit `report.md` | 15 min | Hygiene |
| 3 | Redact secrets in `LogInterceptor` | 2 h | P0-9 |
| 4 | Clear auth only on `401/403`; keep session on network/5xx | 4 h | P0-8 |
| 5 | Single-flight refresh (`Future` awaited by all 401s) + test | 1 d | P0-7 |
| 6 | Fail-fast env check + remove cleartext from main manifest | 1 d | P0-1, P0-2 |
| 7 | Add iOS permission strings | 30 min | P0-6 |
| 8 | Release keystore + final IDs + icons/splash + display name | 2 d | P0-4 |
| 9 | GitHub Actions: format, analyze, test, debug APK | 1 d | No CI |
| 10 | Google Sign-In platform config + `GoogleAuthService` abstraction | 2 d | P0-3 |

Then Phase 1 flows (`carId`, media pipeline, add/edit car, VIN prefill, settings application),
Phase 2 features (specs UI, reminders, offline cache), Phase 3 hardening (test pyramid, goldens,
store assets, beta). Timelines in `report.md` §11.

<div style="page-break-after: always;"></div>

## Appendix A — Reproduce this report

```bash
flutter analyze            # expect: No issues found
flutter test               # expect: All tests passed (52)
git log --oneline          # expect: f12b778 first commit
git status --short         # expect: ?? report.md, ?? test-output.txt
```

## Appendix B — Document map

| Document | Purpose |
|---|---|
| `SITREP.md` (this file) | Current status, blockers, and next actions |
| `report.md` | Full engineering review: 33 P1 / 30 P2 detail, completion plan, testing strategy, release checklist |
| `README.md` | Project overview (currently corrupted — see §7) |
| `LICENSE` | MIT |

---

*Prepared 2026-11-26 from a fresh verification pass over the working tree at `f12b778`.*
