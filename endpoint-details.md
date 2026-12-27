# Autivo — Endpoint Details & Phase 0 Report

> Generated 2026-11-28 from source, not from the Swagger annotations (which
> have drifted in one place — see [Known gaps](#13-known-gaps-and-inaccuracies)).
>
> Backend: `C:\Users\khalil\Desktop\autivo-backend`
> App: `C:\Users\khalil\Desktop\autivo`

---

## Table of contents




1. [What was done in Phase 0](#1-what-was-done-in-phase-0)
2. [Project details](#2-project-details)
3. [API conventions](#3-api-conventions)
4. [Endpoint index](#4-endpoint-index)
5. [Health](#5-health)
6. [Auth](#6-auth)
7. [Users](#7-users)
8. [Cars](#8-cars)
9. [Car parts](#9-car-parts)
10. [Maintenance](#10-maintenance)
11. [Vehicle catalog](#11-vehicle-catalog)
12. [Marketplace](#12-marketplace)
13. [Known gaps and inaccuracies](#13-known-gaps-and-inaccuracies)
14. [Frontend ↔ backend mapping](#14-frontend--backend-mapping)
15. [Trying it out](#15-trying-it-out)

---

## 1. What was done in Phase 0

Phase 0 was the "transport and release safety" pass: stop credentials from ever
travelling in the clear, and stop release builds from being signed with a
publicly known key.

### Frontend (`autivo`)

| File | Change | Why |
|---|---|---|
| `android/app/src/main/AndroidManifest.xml` | Removed `android:usesCleartextTraffic="true"` | The attribute applied to **all** build types, so a release APK would happily send passwords over plain HTTP. `targetSdk >= 28` now blocks cleartext by default. |
| `android/app/src/debug/AndroidManifest.xml` | Added `<application android:usesCleartextTraffic="true"/>` | Debug-only opt-in so `flutter run` still reaches `10.0.2.2:5000` / `192.168.x.x:5000`. Manifest merging keeps this out of release and profile builds. |
| `android/app/build.gradle.kts` | Real `signingConfigs.release` loaded from `android/key.properties`; release builds **fail** with instructions instead of falling back to the debug key; keystore path validated at configuration time | Shipping signed with `debug.keystore` means anyone can produce a "valid" update for the app. |
| `android/key.properties` | Created (gitignored) | Points at the keystore, holds the credentials. |
| `android/scripts/create-release-keystore.ps1` | New | Reproducible keystore creation with a random 32-char password. |
| `lib/core/config/api_config.dart` | Release builds **throw** at startup if the resolved base URL starts with `http://`; added `resolvedFrom` for diagnostics | Turns a silent plaintext deployment into an immediate, loud failure. |
| `lib/core/network/log_redactor.dart` | New — redacts `authorization`, `cookie`, `password`, `*Token`, `otp`, `code`, … | Dio's `LogInterceptor` was printing bearer tokens and passwords to the console. |
| `lib/di.dart` | `LogInterceptor` now writes through `redactSensitive` | Redaction at the sink, so no call site can forget it. |
| `test/log_redactor_test.dart` | New — 9 tests | Covers headers, JSON bodies, query strings and false positives (`statusCode`, `tokenCount`). |

**Keystore** (kept outside the repo on purpose):

- Path: `C:\Users\khalil\.android-keys\autivo\release-key.jks`
- Alias: `autivo`
- Certificate SHA-256: `A7:B3:D1:FC:A0:74:4E:BF:0A:FE:9D:17:F2:41:65:4B:21:90:29:19:42:5A:19:5F:52:6F:5F:03:8E:42:59:74`
- Password: in `android/key.properties` (gitignored)

> **Back both the keystore and `key.properties` up somewhere offline.** Losing
> them means you can never ship another update to an installed app.

### Backend (`autivo-backend`)

| File | Change | Why |
|---|---|---|
| `src/config/env.ts` | `CORS_ORIGIN` default changed from `*` to `''`; new `parseCorsOrigins`; production **refuses to boot** on `*` | `*` reflected any origin. The only browser client is Swagger, served same-origin. |
| `src/app/app.ts` | `cors({ origin: env.corsOrigins })` | Empty value emits no CORS headers at all, so browsers block cross-origin reads. |
| `.env` | `CORS_ORIGIN=` (empty) | Deny cross-origin by default. |
| `.env.example` | New | Documents every variable with production-grade guidance. |
| `ARCHITECTURE.md`, `IMPLEMENTATION.md` | Updated CORS rows | Docs no longer claim `*` is the default. |

### Verification

| Check | Result |
|---|---|
| `npm run typecheck` | clean |
| `npm test` | **136 / 136 passed** (15 files) |
| `flutter analyze` | **No issues found** |
| `flutter test` | **61 / 61 passed** (52 existing + 9 new) |
| `flutter build apk --release` | **✓ passed** — `app-release.apk` (56.6 MB), signed with the release key, `apksigner verify` → Verifies |

### Release build verification

| Check | Result |
|---|---|
| Artifact | `build\app\outputs\flutter-apk\app-release.apk` — 59,382,675 bytes |
| Signature | `Verifies` · v2 scheme **true** (v1 false — expected, `minSdkVersion=24`) |
| Signer DN | `CN=autivo, OU=autivo, O=autivo, L=Unknown, ST=Unknown, C=TN` |
| Signer SHA-256 | `a7b3d1fca0744ebf0afe9d17f241654b21902919425a195f526f5f038e425974` — matches the keystore |
| Release merged manifest | **no** `android:usesCleartextTraffic` attribute → plain HTTP blocked |
| Debug merged manifest | `android:usesCleartextTraffic="true"` → dev server still reachable |

### Release build: failure encountered and fixed

The first attempt failed with:

```
Execution failed for task ':app:validateSigningRelease'.
> Keystore file
  'C:\Users\khalil\Desktop\autivo\android\app\C:Userskhalil.android-keysautivo
  elease-key.jks' not found for signing config 'release'
```

Cause: `java.util.Properties.load()` treats `\` as an escape character. The
original `storeFile=C:\Users\khalil\.android-keys\autivo\release-key.jks` line
was un-escaped into `C:Userskhalil.android-keysautivo\release-key.jks` (`\r`
became a carriage return), which then resolved as a *relative* path under
`android/app/`.

**Fix applied** — forward slashes in `android/key.properties`:

```properties
storeFile=C:/Users/khalil/.android-keys/autivo/release-key.jks
```

(Equivalent alternative: double every backslash — `C:\\Users\\...`. Never quote
the value.)

**Hardening added** — `build.gradle.kts` now checks `resolvedStoreFile.isFile`
at configuration time and throws a readable message naming the resolved path,
so a bad path fails in seconds instead of after a full 4-minute build.

---

## 2. Project details

### Overview

Autivo is a vehicle-management app: garage (cars), per-zone part status
("which parts are worn"), maintenance history, a vehicle catalog used to fill
in make/model/year/engine when adding a car, and a Marketplace where owners
list their cars for sale, set visibility/contact preferences, receive price
offers, and chat with buyers.

### Stack

| Layer | Technology |
|---|---|
| Mobile app | Flutter / Dart, `go_router`, `provider`, `dio`, `get_it`, `flutter_secure_storage`, `flutter_map` (OpenStreetMap), `web_socket_channel` |
| Backend | Node.js, TypeScript (ESM), Express 5, `ws` |
| Database | MongoDB via Mongoose 9 |
| Validation | Zod 4 (env, request bodies, params) |
| Passwords | argon2id (`ARGON2_MEMORY_COST=19456`, `TIME_COST=2`, `PARALLELISM=1`) |
| Tokens | JWT HS256, separate access/refresh secrets, `iss=autivo-api`, `aud=autivo-clients` |
| External | NHTSA vPIC (VIN decode), VehDB (optional specs), Google Identity (optional) |

### Backend layering

```
presentation  → routes, controllers, validators (HTTP only)
application   → use cases, DTOs (business rules, no framework imports)
domain        → entities, value objects, repository/service ports
infrastructure→ Mongo repositories, argon2, JWT services, external HTTP
```

Composition happens once in `src/app/container.ts`; `src/app/app.ts` wires
middleware; `src/app/routes.ts` mounts the module routers.

### App layering

```
presentation → views (screens), viewmodels (ChangeNotifier)
domain       → entities, repository interfaces, use cases
data         → models, API data sources, repository implementations
core         → config, network (dio + interceptors), storage, localization
```

`lib/di.dart` builds the whole graph (`get_it`), including the Dio instance and
its interceptors.

### Authentication model

- **Access token** — JWT, 15 min, stateless, sent as `Authorization: Bearer <token>`.
- **Refresh token** — JWT with a `jti`, 7 days, **separate secret**. The server
  stores only `sha256(token)` in `refreshtokens` (unique index + TTL index).
- **Rotation** — every refresh revokes the presented session and issues a new pair.
- **Reuse detection** — presenting an already-rotated refresh token revokes
  **every** session for that user.
- **Password reset** — opaque 48-byte token, SHA-256 at rest, single use, 15 min
  TTL, all previous tokens invalidated; reset revokes all refresh sessions.
- **Change password** — revokes all refresh sessions.
- **Enumeration resistance** — login equalises timing with a dummy hash;
  forgot-password always returns the same message.

---

## 3. API conventions

| Item | Value |
|---|---|
| Base path | `/api/v1` |
| Base URL (dev) | `http://localhost:5000/api/v1` (desktop / iOS) / `http://10.0.2.2:5000/api/v1` (Android emulator) |
| Base URL override | `--dart-define=API_BASE_URL=http://<LAN_IP>:5000/api/v1` |
| Content type | `application/json` (uploads: `multipart/form-data`) |
| Auth header | `Authorization: Bearer <accessToken>` |
| Marketplace WS | `ws://localhost:5000/ws/marketplace?token=<accessToken>` (origin derived from `API_BASE_URL`) |
| Swagger UI | `http://localhost:5000/docs` |
| OpenAPI JSON | `http://localhost:5000/docs-json` |
| Static media | `http://localhost:5000/images/...` |

### Success envelope

```json
{ "success": true, "data": { } }
```

### Error envelope

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The submitted data is invalid",
    "details": [{ "field": "email", "message": "Please provide a valid email address" }]
  }
}
```

`details` is present only for `422 VALIDATION_ERROR`.

### Status codes used

| Code | Meaning in this API |
|---|---|
| `200` | OK |
| `201` | Created (register, create car, create maintenance) |
| `401` | Missing/invalid access token, bad credentials, invalid/expired reset token |
| `403` | Authenticated but not allowed (not the owner, Google sign-in disabled) |
| `404` | Resource not found |
| `409` | Conflict (email / VIN / Tunisian plate / active listing / offer already exists or is already decided) |
| `422` | Validation failed (Zod) |
| `429` | Rate limit exceeded |
| `500` | Unhandled server error |
| `502` | Upstream (NHTSA/VehDB) failure |

### Rate limits

Two per-IP limiters, both with `RateLimit-*` (draft-7) headers:

| Limiter | Default | Applied to |
|---|---|---|
| `authRateLimiter` | 30 requests / 15 min | every `POST` under `/auth` |
| `writeRateLimiter` | 100 requests / 10 min | all mutating routes (`POST`/`PUT`/`PATCH`/`DELETE`) |

Reads (`GET`) are not rate limited. `X-Forwarded-For` is ignored unless
`TRUST_PROXY` is set.

---

## 4. Endpoint index

52 REST routes total (plus the `/ws/marketplace` WebSocket upgrade).

| # | Method | Path | Auth | Limiter |
|---|---|---|---|---|
| 1 | GET | `/health` | — | — |
| 2 | POST | `/auth/register` | — | auth |
| 3 | POST | `/auth/login` | — | auth |
| 4 | GET | `/auth/me` | ✅ | — |
| 5 | POST | `/auth/refresh` | — | auth |
| 6 | POST | `/auth/logout` | — | auth |
| 7 | POST | `/auth/forgot-password` | — | auth |
| 8 | POST | `/auth/reset-password` | — | auth |
| 9 | POST | `/auth/google` | — | auth |
| 10 | GET | `/users/me` | ✅ | — |
| 11 | PATCH | `/users/me` | ✅ | write |
| 12 | POST | `/users/me/avatar` | ✅ | write |
| 13 | DELETE | `/users/me/avatar` | ✅ | write |
| 14 | PATCH | `/users/me/preferences` | ✅ | write |
| 15 | PUT | `/users/me/email` | ✅ | write |
| 16 | PUT | `/users/me/password` | ✅ | write |
| 17 | POST | `/cars` | ✅ | write |
| 18 | GET | `/cars` | ✅ | — |
| 19 | POST | `/cars/decode-vin` | ✅ | write |
| 20 | POST | `/cars/:id/image` | ✅ | write |
| 21 | DELETE | `/cars/:id/image` | ✅ | write |
| 22 | GET | `/cars/:id` | ✅ | — |
| 23 | PATCH | `/cars/:id` | ✅ | write |
| 24 | DELETE | `/cars/:id` | ✅ | write |
| 25 | GET | `/cars/:carId/parts` | ✅ | — |
| 26 | GET | `/cars/:carId/parts/:partId` | ✅ | — |
| 27 | PUT | `/cars/:carId/parts/:partId` | ✅ | write |
| 28 | DELETE | `/cars/:carId/parts/:partId` | ✅ | write |
| 29 | GET | `/cars/:carId/maintenance` | ✅ | — |
| 30 | POST | `/cars/:carId/maintenance` | ✅ | write |
| 31 | GET | `/cars/:carId/maintenance/:id` | ✅ | — |
| 32 | PATCH | `/cars/:carId/maintenance/:id` | ✅ | write |
| 33 | DELETE | `/cars/:carId/maintenance/:id` | ✅ | write |
| 34 | GET | `/vehicles/makes` | ✅ | — |
| 35 | GET | `/vehicles/models` | ✅ | — |
| 36 | GET | `/vehicles/years` | ✅ | — |
| 37 | GET | `/vehicles/configurations` | ✅ | — |
| 38 | GET | `/vehicles/engines` | ✅ | — |
| 39 | GET | `/vehicles/transmissions` | ✅ | — |
| 40 | GET | `/vehicles/specs` | ✅ | — |
| 41 | GET | `/marketplace/conversations` | ✅ | — |
| 42 | GET | `/marketplace/conversations/:id` | ✅ | — |
| 43 | POST | `/marketplace/conversations/:id/messages` | ✅ | write |
| 44 | PATCH | `/marketplace/offers/:offerId` | ✅ | write |
| 45 | GET | `/marketplace` | ✅ | — |
| 46 | POST | `/marketplace` | ✅ | write |
| 47 | GET | `/marketplace/:id` | ✅ | — |
| 48 | PATCH | `/marketplace/:id` | ✅ | write |
| 49 | DELETE | `/marketplace/:id` | ✅ | write |
| 50 | POST | `/marketplace/:id/offers` | ✅ | write |
| 51 | GET | `/marketplace/:id/offers` | ✅ | — |
| 52 | POST | `/marketplace/:id/conversations` | ✅ | write |

---

## 5. Health

### `GET /health`

Liveness probe. No auth, no rate limit.

**Response `200`**

```json
{
  "success": true,
  "data": {
    "status": "up",
    "service": "autivo-backend",
    "timestamp": "2026-11-28T21:04:11.482Z"
  }
}
```

---

## 6. Auth

All auth routes are unauthenticated (they *issue* credentials) and sit behind
the 30-requests/15-minutes limiter.

### Shared response types

**`AuthTokens`**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIs...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIs...",
  "tokenType": "Bearer",
  "accessTokenExpiresIn": 900,
  "refreshTokenExpiresAt": "2026-12-05T21:04:11.482Z"
}
```

**`UserProfile`**

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "firstName": "Ahmed",
  "lastName": "Ben Ali",
  "email": "ahmed@example.com",
  "avatar": null,
  "isEmailVerified": false,
  "isActive": true,
  "authProvider": "local",
  "preferences": { "language": "en", "distanceUnit": "km", "currency": "TND" },
  "createdAt": "2026-09-01T12:00:00.000Z",
  "updatedAt": "2026-09-01T12:00:00.000Z"
}
```

---

### `POST /auth/register`

Creates a local account and immediately returns a signed-in session.

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `firstName` | string | ✅ | 2–40 chars, letters/spaces/`'`/`-` |
| `lastName` | string | ✅ | 2–40 chars, same |
| `email` | string | ✅ | valid email, normalised to lowercase |
| `password` | string | ✅ | 8–128 chars, must contain lower, upper, digit, special |
| `preferences` | object | — | `language` (`en`\|`fr`\|`ar`), `distanceUnit` (`km`\|`mi`), `currency` (`TND`\|`EUR`\|`USD`) |

```json
{
  "firstName": "Ahmed",
  "lastName": "Ben Ali",
  "email": "ahmed@example.com",
  "password": "StrongPass1!",
  "preferences": { "language": "fr", "distanceUnit": "km", "currency": "TND" }
}
```

**Response `201`** → `{ "user": UserProfile, "tokens": AuthTokens }`

**Errors** `409 EMAIL_ALREADY_EXISTS`, `422 VALIDATION_ERROR`, `429`

---

### `POST /auth/login`

**Body** `{ "email": string, "password": string }`

**Response `200`** → `{ "user": UserProfile, "tokens": AuthTokens }`

**Errors** `401 INVALID_CREDENTIALS` (identical for unknown email and wrong
password; timing is equalised), `403 ACCOUNT_DISABLED`, `422`, `429`

---

### `GET /auth/me`

Requires `Authorization: Bearer <accessToken>`.

**Response `200`** → `{ "user": UserProfile }`

**Errors** `401` (missing/expired/invalid token, or account deleted/deactivated
between token issue and request)

---

### `POST /auth/refresh`

Rotates the session: the presented refresh token is revoked and a new pair is
issued. Replaying a rotated token revokes **all** sessions for the user.

**Body** `{ "refreshToken": string }` (20–4096 chars)

**Response `200`** → `{ "tokens": AuthTokens }`

**Errors** `401 INVALID_REFRESH_TOKEN`, `429`

---

### `POST /auth/logout`

Idempotent. Omitting the token still returns `200`.

**Body** `{ "refreshToken"?: string }`

**Response `200`**

```json
{ "success": true, "data": { "message": "Logged out successfully" } }
```

---

### `POST /auth/forgot-password`

**Body** `{ "email": string }`

Always returns the same response, whether or not the account exists
(anti-enumeration). Invalidates any previously issued reset token.

**Response `200`**

```json
{
  "success": true,
  "data": {
    "message": "If an account with that email exists, a password reset link has been sent."
  }
}
```

> ⚠️ **No email is actually sent.** The token is only written to the debug log
> in non-production (`container.ts` → `onResetTokenIssued`). There is no email
> transport in the codebase. See [Known gaps](#13-known-gaps-and-inaccuracies).

---

### `POST /auth/reset-password`

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `token` | string | ✅ | 20–256 chars, from the reset flow |
| `password` | string | ✅ | same policy as register |

**Response `200`**

```json
{
  "success": true,
  "data": {
    "message": "Your password has been reset successfully. Please sign in with your new password."
  }
}
```

Side effects: token marked used, all refresh sessions revoked.

**Errors** `401 INVALID_PASSWORD_RESET_TOKEN` (invalid, expired, already used),
`422`, `429`

---

### `POST /auth/google`

Exchanges a Google ID token for an Autivo session. Creates the account on first
use (`authProvider: "google"`).

**Body**

| Field | Type | Required |
|---|---|---|
| `idToken` | string | ✅ (20–4096 chars) |
| `preferences` | object | — |

**Response `200`** → `{ "user": UserProfile, "tokens": AuthTokens }`

**Errors** `403 GOOGLE_SIGN_IN_DISABLED` when `GOOGLE_CLIENT_ID` is unset,
`401` for an invalid/expired Google token, `429`

---

## 7. Users

All routes require a bearer token and operate on the caller's own account.

### `GET /users/me`

**Response `200`** → `{ "user": UserProfile }`

Same payload as `GET /auth/me`; kept for the profile screen's data source.

---

### `PATCH /users/me`

Partial profile update — send only what changed.

**Body** (all optional)

| Field | Type | Rules |
|---|---|---|
| `firstName` | string | 2–40 |
| `lastName` | string | 2–40 |
| `avatar` | string \| null | max 512 chars; `null` clears |

**Response `200`** → `{ "user": UserProfile }`

**Errors** `401`, `404 USER_NOT_FOUND`, `422`

---

### `POST /users/me/avatar`

`multipart/form-data`, field name **`avatar`**, JPEG/PNG/WebP, max **5 MB**.
Stored under `/images/avatars` and referenced by a relative URL.

**Response `200`** → `{ "user": UserProfile }`

**Errors** `401`, `422` (wrong type / too large)

> Not currently called by the Flutter app — the profile screen has no picker yet.

---

### `DELETE /users/me/avatar`

Removes the stored file and nulls `avatar`.

**Response `200`** → `{ "user": UserProfile }`

**Errors** `401`

---

### `PATCH /users/me/preferences`

**Body**

```json
{ "preferences": { "language": "ar", "distanceUnit": "mi", "currency": "EUR" } }
```

`preferences` is required; its members are optional and merged into the existing
values.

**Response `200`** → `{ "user": UserProfile }`

**Errors** `401`, `404`, `422`

---

### `PUT /users/me/email`

Requires the current password, so a stolen access token alone cannot move the
account to an attacker's address.

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `newEmail` | string | ✅ | valid email |
| `currentPassword` | string | ✅ | 1–128 chars |

**Response `200`** → `{ "user": UserProfile }`

**Errors** `401 INVALID_PASSWORD`, `409 EMAIL_ALREADY_IN_USE`, `422`

---

### `PUT /users/me/password`

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `currentPassword` | string | ✅ | 1–128 |
| `newPassword` | string | ✅ | strong password policy |

**Response `200`**

```json
{ "success": true, "data": { "message": "Password changed successfully. Please sign in again." } }
```

Side effect: **all refresh sessions are revoked**, so every other device must
sign in again.

**Errors** `401 INVALID_PASSWORD`, `422`, `429`

---

## 8. Cars

Every car route scopes to the caller: a car owned by someone else returns `403`.

### Tunisian license plates

All plates are validated and stored in the canonical Tunisian format
**`XXX تونس XXXX`** (3 series digits, the Arabic word `تونس`, 4 registration
digits). Seven-digit convenience input (`2411234`, `241 1234`) is normalized
to `241 تونس 1234`; legacy formats such as `123 TU 456` are rejected with
`422 VALIDATION_ERROR`. The plate index is **nationwide unique** across all
owners; a duplicate returns `409 LICENSE_PLATE_ALREADY_EXISTS`.

### `CarProfile`

```json
{
  "id": "…",
  "ownerId": "…",
  "make": "BMW",
  "model": "320d",
  "year": 2019,
  "fuelType": "diesel",
  "transmission": "Automatic",
  "mileage": 126420,
  "color": "#2B2E33",
  "colorName": "Mineral Gray",
  "vin": "WBA8E9C50GK123456",
  "licensePlate": "241 تونس 1234",
  "engine": "2.0L Turbo Diesel",
  "status": "active",
  "statusLabel": "Everything looks good",
  "fuelLabel": "Diesel",
  "image": null,
  "serviceInterval": 10000,
  "createdAt": "2026-09-01T12:00:00.000Z",
  "updatedAt": "2026-09-01T12:00:00.000Z"
}
```

---

### `POST /cars`

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `make` | string | ✅ | 1–50 |
| `model` | string | ✅ | 1–50 |
| `year` | integer | ✅ | 1900–2099 |
| `fuelType` | enum | ✅ | `gasoline` \| `diesel` \| `electric` \| `hybrid` |
| `transmission` | string | ✅ | 1–30 |
| `mileage` | number | ✅ | ≥ 0 |
| `color` | string | ✅ | 1–30 |
| `colorName` | string | ✅ | 1–50 |
| `vin` | string | — | max 17 (optional, defaults to `""`) |
| `licensePlate` | string | ✅ | Tunisian format `XXX تونس XXXX` (7-digit convenience input normalized); nationwide unique |
| `engine` | string | ✅ | 1–100 |
| `status` | enum | — | `active` (default) \| `maintenance` \| `inactive` |
| `image` | string \| null | — | max 512 |
| `serviceInterval` | number | — | ≥ 0, default 10000 |

**Response `201`** → `{ "car": CarProfile }`

**Errors** `401`, `409` (`VIN_ALREADY_EXISTS` per owner, `LICENSE_PLATE_ALREADY_EXISTS` nationwide), `422`, `429`

---

### `GET /cars`

**Response `200`** → `{ "cars": CarProfile[] }`

---

### `POST /cars/decode-vin`

NHTSA vPIC lookup. **This is the only VIN endpoint that exists** — see the note
in [Known gaps](#13-known-gaps-and-inaccuracies).

**Body** `{ "vin": "WBA8E9C50GK123456" }`

Validation (in the use case, not Zod): 17 chars, `A–Z0–9` only, no `I`, `O`, `Q`.

**Response `200`**

```json
{
  "success": true,
  "data": {
    "vin": "WBA8E9C50GK123456",
    "decoded": {
      "make": "BMW",
      "model": "328i",
      "year": 2016,
      "fuelType": "gasoline",
      "fuelLabel": "Gasoline",
      "transmission": "Automatic",
      "bodyClass": "Sedan/Saloon",
      "trim": "…",
      "drivetrain": "…",
      "plantCountry": "GERMANY",
      "engineCylinders": "4",
      "engineHP": "241",
      "doors": "4",
      "engineConfiguration": "…",
      "engineDisplacementL": "2.0",
      "transmissionSpeeds": "8",
      "valveTrainDesign": "…",
      "plantCity": "…",
      "plantState": "…",
      "manufacturer": "BMW",
      "vehicleType": "Passenger Car",
      "batteryKWh": null,
      "electrificationLevel": null,
      "engineKw": 180,
      "displacementCc": 1998
    },
    "missingFields": ["…"],
    "suggestions": {},
    "source": "nhtsa",
    "confidence": 0.92
  }
}
```

**Errors** `422 INVALID_VIN_FORMAT`, `404 VIN_NOT_FOUND`, `502 UPSTREAM_ERROR`

---

### `POST /cars/:id/image`

`multipart/form-data`, field name **`image`**, JPEG/PNG/WebP, max **5 MB**.

**Response `200`** → `{ "car": CarProfile }` (with the new `image` URL)

**Errors** `401`, `403` (not owner), `404`, `422`

> Not currently called by the Flutter app.

---

### `DELETE /cars/:id/image`

**Response `200`** → `{ "car": CarProfile }` (with `image: null`)

**Errors** `401`, `403`, `404`

> Not currently called by the Flutter app.

---

### `GET /cars/:id`

**Response `200`** → `{ "car": CarProfile }`

**Errors** `401`, `403`, `404`

---

### `PATCH /cars/:id`

Any subset of the create fields. `vin` is optional (max 17 chars);
`licensePlate` follows the same Tunisian format and nationwide uniqueness rules.

**Response `200`** → `{ "car": CarProfile }`

**Errors** `401`, `403`, `404`, `409`, `422`

---

### `DELETE /cars/:id`

Hard delete.

**Response `200`**

```json
{ "success": true, "data": { "message": "Car deleted successfully" } }
```

**Errors** `401`, `403`, `404`

---

## 9. Car parts

A "part status" is a tag on one of 30 fixed zones of a car. `partId` is the zone
identifier, so the route is `PUT` (upsert), not `POST`.

**Valid `partId` values**

```
engine, battery, alternator, radiator, air-filter, oil-filter, belts,
transmission, front-left-brake, front-right-brake, rear-left-brake,
rear-right-brake, front-left-suspension, front-right-suspension,
rear-left-suspension, rear-right-suspension, front-left-tire, front-right-tire,
rear-left-tire, rear-right-tire, exhaust, fuel-system, cooling, steering,
headlights, tail-lights, body-front, body-rear, interior, electrical
```

**`CarPartProfile`**

```json
{
  "id": "abc123:engine",
  "carId": "…",
  "ownerId": "…",
  "partId": "engine",
  "status": "replaced",
  "replacedAt": "2026-10-02T00:00:00.000Z",
  "mileageAtReplacement": 45000,
  "notes": "Changed during regular service",
  "createdAt": "…",
  "updatedAt": "…"
}
```

`status` ∈ `original` \| `replaced` \| `serviced` \| `worn` \| `damaged`.

---

### `GET /cars/:carId/parts`

**Response `200`** → `{ "parts": CarPartProfile[] }`

**Errors** `401`, `403`, `404` (car not found / not yours)

---

### `GET /cars/:carId/parts/:partId`

**Response `200`** → `{ "part": CarPartProfile }`

**Errors** `401`, `403`, `404`, `422` (unknown `partId`)

---

### `PUT /cars/:carId/parts/:partId`

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `status` | enum | ✅ | one of the five statuses |
| `replacedAt` | ISO datetime \| null | — | |
| `mileageAtReplacement` | number \| null | — | ≥ 0 |
| `notes` | string \| null | — | max 500 |

**Response `200`** → `{ "part": CarPartProfile }`

**Errors** `401`, `403`, `404`, `422`

---

### `DELETE /cars/:carId/parts/:partId`

Resets the zone to untagged.

**Response `200`** → `{ "message": string }`

**Errors** `401`, `403`, `404`

---

## 10. Maintenance

**`MaintenanceProfile`**

```json
{
  "id": "…",
  "carId": "…",
  "ownerId": "…",
  "type": "maintenance",
  "title": "Oil change",
  "cost": 150,
  "mileage": 45000,
  "date": "2026-10-02T00:00:00.000Z",
  "garage": "BMW Tunis",
  "category": "Routine",
  "notes": null,
  "parts": ["engine", "oil-filter"],
  "nextServiceMileage": 55000,
  "createdAt": "…",
  "updatedAt": "…"
}
```

`type` ∈ `maintenance` \| `repair` \| `paint` \| `accident` \| `fuel` \|
`document` \| `inspection` \| `modification` \| `tires` \| `battery` \|
`electrical`.

---

### `GET /cars/:carId/maintenance`

**Response `200`** → `{ "records": MaintenanceProfile[] }`

**Errors** `401`, `403`, `404`

---

### `POST /cars/:carId/maintenance`

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `type` | enum | ✅ | see above |
| `title` | string | ✅ | 1–200 |
| `cost` | number | ✅ | ≥ 0 |
| `mileage` | number \| null | — | ≥ 0 |
| `date` | ISO datetime | — | defaults to now |
| `garage` | string \| null | — | max 100 |
| `category` | string \| null | — | max 50 |
| `notes` | string \| null | — | max 1000 |
| `parts` | string[] | — | part zone IDs |
| `nextServiceMileage` | number \| null | — | ≥ 0 |

**Response `201`** → `{ "record": MaintenanceProfile }`

**Errors** `401`, `403`, `404`, `422`

---

### `GET /cars/:carId/maintenance/:id`

**Response `200`** → `{ "record": MaintenanceProfile }`

**Errors** `401`, `403`, `404`

---

### `PATCH /cars/:carId/maintenance/:id`

Any subset of the create fields.

**Response `200`** → `{ "record": MaintenanceProfile }`

**Errors** `401`, `403`, `404`, `422`

---

### `DELETE /cars/:carId/maintenance/:id`

**Response `200`** → `{ "message": string }`

**Errors** `401`, `403`, `404`

---

## 11. Vehicle catalog

All require a bearer token and read from the local `vehicleconfigs` collection.
`makes`/`models`/`years` feed the Add Car form; `configurations`/`engines`/
`transmissions` narrow it down; `specs` proxies VehDB.

| Endpoint | Query params | Response `data` |
|---|---|---|
| `GET /vehicles/makes` | — | `{ "makes": string[] }` |
| `GET /vehicles/models` | `make` **required** | `{ "models": string[] }` |
| `GET /vehicles/years` | `make`, `model` **required** | `{ "years": number[] }` |
| `GET /vehicles/configurations` | `make`, `model`, `year` **required** | `{ "configurations": [...] }` |
| `GET /vehicles/engines` | `make`, `model`, `year` **required** | `{ "engines": [...] }` |
| `GET /vehicles/transmissions` | `make`, `model`, `year` **required** | `{ "transmissions": [...] }` |
| `GET /vehicles/specs` | `make` **required**, `model`, `year` optional | `{ "specs": [...] }` |

**Errors**

- `422 MISSING_PARAMETER` when a required query param is absent.
- `GET /vehicles/specs` returns `{ "specs": [] }` (not an error) when
  `VEHDB_API_KEY` is not configured.

---

## 12. Marketplace

All marketplace REST routes require `Authorization: Bearer <accessToken>` and
the write limiter (`100 requests / 10 min`) on mutating routes. Prices are TND
(`currency: "TND"`), integers, `> 0` and `<= 10_000_000`.

### Rules and privacy gating

- A listing references **one of the owner's own cars** (`carId`); a car can
  have at most one `active` listing at a time.
- Four owner-controlled toggles: `showCarDetails`, `showServiceHistory`,
  `acceptOffers`, `openForDiscussion`.
- Buyers always see the listing's public summary + location. Full car fields
  are only included when `showCarDetails` is `true` (the owner always sees
  them). `maintenance` is only included when `showServiceHistory` is `true`
  (or the viewer is the owner).
- A buyer can make **one offer per listing**; re-offering updates a pending
  offer or resubmits a rejected one as `pending`. Accepting an offer rejects
  all other pending offers, sets `acceptedOfferId`, and opens discussion with
  that buyer. Decided offers cannot be flipped again.
- `POST /marketplace/:id/conversations` is allowed for the owner, or for a
  buyer when `openForDiscussion` is `true` / an offer was accepted. Only
  conversation participants can read/send messages.

### `GET /marketplace`

Query params: `q` (search city/governorate/description), `governorate` (one of
Tunisia's 24 governorates), `minPrice`, `maxPrice`, `mine=true` (own listings,
any status), `status` (`active` | `sold` | `closed`). Public browse defaults to
`status=active`.

**Response `200`** → `{ "listings": ListingView[] }`

### `POST /marketplace`

**Body**

| Field | Type | Required | Rules |
|---|---|---|---|
| `carId` | string | ✅ | must belong to the caller |
| `price` | number | ✅ | `1..10_000_000`, rounded |
| `description` | string | — | max 2000 chars, default `""` |
| `location` | object | ✅ | `governorate` (valid TN governorate), `city` (1–80), `address` (≤ 200 or null), `latitude` (30–38), `longitude` (7–12) |
| `showCarDetails` | boolean | — | default `true` |
| `showServiceHistory` | boolean | — | default `false` |
| `acceptOffers` | boolean | — | default `true` |
| `openForDiscussion` | boolean | — | default `false` |

**Response `201`** → `{ "listing": ListingView }`

**Errors** `401`, `403 FORBIDDEN` (not your car), `404 CAR_NOT_FOUND`,
`409 LISTING_ALREADY_EXISTS`, `422`, `429`

### `GET /marketplace/:id`

**Response `200`** → `{ "listing": ListingView }`

`ListingView` contains `id`, `carId`, `ownerId`, `price`, `currency`,
`description`, `location`, the four visibility/contact booleans, `status`,
`acceptedOfferId`, `car` (full `CarDto` or `PublicCarDto`), `owner`,
`offersCount`, `myOffer`, `conversationId`, plus `offers` (owner only) and
`maintenance` (owner or `showServiceHistory`).

**Errors** `401`, `404 LISTING_NOT_FOUND`

### `PATCH /marketplace/:id`

Any subset of `price`, `description`, `location`, the four toggles, and
`status` (`active` | `sold` | `closed`). Owner only.

**Response `200`** → `{ "listing": ListingView }`

**Errors** `401`, `403 FORBIDDEN`, `404 LISTING_NOT_FOUND`, `422`

### `DELETE /marketplace/:id`

Owner only; also removes the listing's conversations and messages.

**Response `200`** → `{ "message": "Listing deleted successfully" }`

**Errors** `401`, `403`, `404`

### `POST /marketplace/:id/offers`

**Body** `{ "price": number, "message"?: string }` (`message` ≤ 1000 chars).

**Response `201`** → `{ "offer": OfferView }`

**Errors** `401`, `403 FORBIDDEN` (own listing) / `OFFERS_DISABLED`,
`404 LISTING_NOT_FOUND`, `409 LISTING_NOT_ACTIVE` / `OFFER_ALREADY_ACCEPTED`,
`422`

### `GET /marketplace/:id/offers`

Owner sees all offers with buyer info; a buyer sees only their own offer(s).

**Response `200`** → `{ "offers": OfferView[] }`

### `PATCH /marketplace/offers/:offerId`

Owner of the listing only. **Body** `{ "status": "accepted" | "rejected" }`.
Accepting rejects other pending offers and opens the conversation with that
buyer.

**Response `200`** → `{ "offer": OfferView, "listing": ListingView, "conversation": ConversationView | null }`

**Errors** `401`, `403 FORBIDDEN`, `404 OFFER_NOT_FOUND`,
`409 OFFER_ALREADY_DECIDED` / `OFFER_ALREADY_ACCEPTED`, `422`

### `POST /marketplace/:id/conversations`

Optional body `{ "buyerId"?: string }` (owner passes a buyer's id; buyer omits
it). Opens or returns the existing conversation for that listing/buyer pair.

**Response `200`** → `{ "conversation": ConversationView }`

**Errors** `401`, `403 FORBIDDEN` (discussion closed), `404`, `422`

### `GET /marketplace/conversations`

**Response `200`** → `{ "conversations": ConversationView[] }` (only the
caller's conversations, with `lastMessage` and `unreadCount`).

### `GET /marketplace/conversations/:id`

**Response `200`** → `{ "conversation": ConversationView }` including
`messages: MessageView[]`. Marks the conversation read for the caller.

**Errors** `401`, `403`, `404`

### `POST /marketplace/conversations/:id/messages`

**Body** `{ "text": string }` (1–2000 chars). REST fallback for the WS
`message:send` event; both paths emit `message:new`.

**Response `201`** → `{ "message": MessageView }`

**Errors** `401`, `403`, `404`, `422`

### WebSocket `/ws/marketplace`

Upgrade URL: `ws(s)://<host>:5000/ws/marketplace?token=<accessToken>`.
Missing/invalid access tokens are rejected with `401`. Client → server JSON
messages:

| `type` | Payload | Server reply |
|---|---|---|
| `ping` | — | `pong` |
| `conversation:join` | `conversationId` | `conversation:joined` |
| `message:send` | `conversationId`, `text` | `message:ack` + `message:new` broadcast |
| `typing` | `conversationId`, `isTyping` | `typing` broadcast to other participants |

Server → client events: `message:new`, `offer:new` (to owner), `offer:status`
(to buyer), `listing:updated` (broadcast), `error`. The Flutter client uses
this socket live and falls back to REST polling when disconnected.

---

## 13. Known gaps and inaccuracies

| # | Issue | Impact |
|---|---|---|
| 1 | **Password reset is not OTP-based.** Backend mints an opaque link token; no 6-digit code exists anywhere. | The requested OTP flow is a **new feature**, not a fix. Planned in Phase 1–2. |
| 2 | **No email transport.** `onResetTokenIssued` only logs in non-production. | Reset is non-functional in production — a hard blocker. |
| 3 | **The reset link cannot open the app.** No Android intent filters / iOS associated domains; `ResetPasswordScreen` reads `?token=`. | Even with email, tapping the link goes nowhere. |
| 4 | **Swagger documents `GET /cars/decode-vin/{vin}`, which does not exist.** `buildVinDecodeRouter` is defined in `vin-decode.routes.ts` but never mounted; the real route is `POST /cars/decode-vin`. | `/docs` misleads integrators; the route file is dead code. |
| 5 | **Avatar / car-image upload endpoints are unused by the app.** | Backend surface is ahead of the UI. |
| 6 | **Google sign-in is disabled** (`GOOGLE_CLIENT_ID` unset, no platform client IDs). | The button exists and returns `403`. |
| 7 | **`isEmailVerified` is never enforced.** Local accounts are created with `false` and nothing changes it. | No email ownership check. |
| 8 | **Access tokens cannot be revoked** for their 15-minute life (no `jti` denylist). | Accepted trade-off; should be documented for users. |
| 9 | **Global rate limit only** — no per-account lockout, no per-endpoint OTP budget. | Credential stuffing is throttled per IP, not per account. |
| 10 | **Marketplace chat needs an open socket or polling.** No push notifications; messages sent while the app is closed are delivered on reconnect / next poll. | Buyers and sellers may see new messages with a delay when offline. |
| 11 | **Marketplace REST routes are not yet in Swagger.** Static OpenAPI annotations only cover the pre-marketplace routes. | `/docs` does not list `/marketplace/*`; see [section 12](#12-marketplace). |

---

## 14. Frontend ↔ backend mapping

What the Flutter app actually calls (`lib/core/constants/endpoints/`):

| App constant | Endpoint | Used by |
|---|---|---|
| `CommonEndpoints.health` | `GET /health` | — (not called) |
| `AuthEndpoints.register` | `POST /auth/register` | Register screen |
| `AuthEndpoints.login` | `POST /auth/login` | Login screen |
| `AuthEndpoints.me` | `GET /auth/me` | `AuthViewModel.loadUser` on startup |
| `AuthEndpoints.refresh` | `POST /auth/refresh` | `AuthInterceptor` on `401` |
| `AuthEndpoints.logout` | `POST /auth/logout` | Logout action |
| `AuthEndpoints.forgotPassword` | `POST /auth/forgot-password` | Forgot-password screen |
| `AuthEndpoints.resetPassword` | `POST /auth/reset-password` | Reset screen (token from query string) |
| `AuthEndpoints.google` | `POST /auth/google` | Login/register Google button |
| `UserEndpoints.me` | `GET /users/me` | Profile screen |
| `UserEndpoints.updatePreferences` | `PATCH /users/me/preferences` | Settings screen |
| `UserEndpoints.changeEmail` | `PUT /users/me/email` | Security screen |
| `UserEndpoints.changePassword` | `PUT /users/me/password` | Security screen |
| `CarEndpoints.cars` | `POST` / `GET /cars` | Garage |
| `CarEndpoints.byId` | `GET` / `PATCH` / `DELETE /cars/:id` | Car detail |
| `CarEndpoints.decodeVin` | `POST /cars/decode-vin` | VIN decode screen |
| `CarEndpoints.parts` | `GET /cars/:carId/parts` | Health screen |
| `CarEndpoints.partById` | `GET` / `PUT` / `DELETE /cars/:carId/parts/:partId` | Health screen |
| `CarEndpoints.maintenance` | `GET` / `POST /cars/:carId/maintenance` | Services |
| `CarEndpoints.maintenanceById` | `GET` / `PATCH` / `DELETE …/:id` | Maintenance detail |
| `CatalogEndpoints.*` | `GET /vehicles/{makes,models,years,configurations,engines,transmissions,specs}` | Add Car / catalog picker |
| `MarketplaceEndpoints.*` | `/marketplace`, `/marketplace/:id`, `/marketplace/:id/offers`, `/marketplace/offers/:offerId`, `/marketplace/:id/conversations`, `/marketplace/conversations`, `/marketplace/conversations/:id`, `/marketplace/conversations/:id/messages` | Marketplace browse, listing form/detail, offers, conversations, chat |
| `ApiConfig.wsBaseUrl` | `ws(s)://<host>:5000/ws/marketplace?token=<accessToken>` | `MarketplaceViewModel` live chat/offers |

**Backend-only (no app caller yet):** `POST/DELETE /users/me/avatar`,
`POST/DELETE /cars/:id/image`, `GET /users/me` (the app uses `GET /auth/me`).

---

## 15. Trying it out

Start the backend (MongoDB on `127.0.0.1:27017`):

```powershell
cd C:\Users\khalil\Desktop\autivo-backend
npm run dev
```

Interactive docs: <http://localhost:5000/docs>

Quick smoke test:

```powershell
# health
curl http://localhost:5000/api/v1/health

# register
curl -X POST http://localhost:5000/api/v1/auth/register `
  -H "Content-Type: application/json" `
  -d '{\"firstName\":\"Ahmed\",\"lastName\":\"Ben Ali\",\"email\":\"ahmed@example.com\",\"password\":\"StrongPass1!\"}'

# authenticated call (paste the accessToken from the register response)
curl http://localhost:5000/api/v1/cars `
  -H "Authorization: Bearer <accessToken>"
```

The app is configured to use this local backend API by default:

```powershell
http://localhost:5000/api/v1        # desktop / iOS simulator
http://10.0.2.2:5000/api/v1         # Android emulator
```

For a physical device on the same network, override the origin at build/run time:

```powershell
flutter run --dart-define=API_BASE_URL=http://<LAN_IP>:5000/api/v1
flutter build apk --release --dart-define=API_BASE_URL=http://<LAN_IP>:5000/api/v1
```

The WebSocket chat origin is derived from `API_BASE_URL` (`ws://<host>:5000`).
Run or build without defines to use localhost / `10.0.2.2`:

```powershell
flutter run
flutter build apk --release
```
