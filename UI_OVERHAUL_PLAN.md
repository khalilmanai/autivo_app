# Autivo — Clean UI Overhaul & Responsive Sync Plan

## Goal
Full visual overhaul of the Autivo Flutter app (vehicle management) into a **clean, synced, responsive** UI. Aesthetic target: **Cupertino-inspired and uncluttered** — use platform system typography, grouped surfaces, native-style controls and navigation, with restrained accent gradients and consistent tokens.

## Locked decisions (from user)
- **Scope:** Full visual overhaul, **all screens**.
- **Responsive:** Phones + large-screen safe → fluid layouts, max-width content caps, reflow; **no** tablet side-rails / master-detail.
- **Themes:** Keep all **3** (white / black / nightOwl); must look great in each.
- **Behavior:** **Visuals only.** Do NOT change routes, ViewModels, API calls, state, or navigation flow.
- **Aesthetic:** Cupertino visual language across iOS and Android, while retaining the app's three color themes.

## Constraints / guardrails
- Presentation layer only (`lib/presentation/**`, `lib/core/widgets/**`, `lib/app/theme/**`). No edits to `lib/data`, `lib/domain`, `lib/core/network`, `lib/di.dart`, viewmodels, or routes.
- Reuse existing tokens (`AppSpacing`, `AppRadius`, `AppIconSize`, `AppTextScale`, `AppElevation`, `AppGradients`). No new magic numbers.
- Keep `main.dart`, `app.dart`, `theme_controller.dart` behavior intact.
- Validate with `flutter analyze` (toolchain present: Flutter 3.41.7 / Dart 3.11.5).

---

## Phase 0 — Responsive foundation (do first)
1. **Add `lib/app/theme/tokens/breakpoints.dart`** with `AppBreakpoint` (compact `<600`, medium `600–1024`, expanded `>1024`) + helpers `gutterFor(width)`, `contentMaxWidthFor(width)`, `gridColumnsFor(width, {min, max})`. Export from `app/theme/index.dart`.
2. **Add `lib/core/widgets/app_page_container.dart`** — `AppPageContainer` that centers content and caps width (default content max `720`, forms/auth max `560`) using `LayoutBuilder`. Export from `core/widgets/index.dart`.
3. **Extend `AppScaffold`** (`app_scaffold.dart`): add `maxContentWidth` (default `720`) param; wrap body column in `Align(center)` + `ConstrainedBox`. Header/actions stay full-width but inner content capped.
4. **Responsive grid helper**: small `AppResponsiveGrid` (or a `gridColumnsFor` usage) to replace fixed `crossAxisCount`/`childAspectRatio`.

## Phase 1 — Component consolidation (single source of truth)
5. **`dashboard_widgets.dart` becomes canonical** for `MetricTile`, `ProgressMeter`, `IconBadge`, `PageHeader`, `StatusPill`, `StatusBadge`, `InfoRow`. Tokenize its internal magic numbers (18/8/12/11 → tokens).
6. **Remove duplicate public `MetricTile` + `ProgressMeter`** from `car_detail_screen.dart` (~lines 973–1032); import shared from `core/widgets`.
7. **Replace ad-hoc stat containers** with shared `StatCard`/`MetricTile`: garage `_Stat` (`garage_screen.dart`), services `_metric`/`_SummaryHeader` (`maintenance_screen.dart`), health `_BackendStatusCard` (`health_screen.dart`).
8. **Unify status badge** → `AppBadge` everywhere; remove inline Container pill in garage `_CarCard`.
9. **Unify section headers**: canonical = `SectionHeader` (uppercase eyebrow) for in-page sections; `AppScaffold` title / `PageHeader` for page titles. Replace add_car `_section`, add_maintenance `_sectionHeader`, and plain `Text(large w800)` headers in profile/settings/health.
10. **Add shared `LabeledSelect`** (`app_select.dart`, exported) to replace re-implemented `_select`/`_selectField`/`_sectionSelect` in 6 files (register, add_car, car_detail, settings, add_maintenance, maintenance_detail).
11. **Extract shared car-picker bottom sheet** (`car_picker_sheet.dart`) used by maintenance + health (remove verbatim duplicate).
12. **Unify auth logo** → one shape (rounded-square radius 20) + one icon-badge style across splash/login/forgot/reset/register/onboarding.

## Phase 2 — Auth (6 screens)
13. `splash_screen.dart`: logo 112→token-based, unify logo shape, keep animation.
14. `onboarding_screen.dart`: Lottie 240→responsive (clamp), unify brand chip, dot sizes→tokens.
15. `login_screen.dart`: maxWidth 520 via `AppPageContainer`, logo 72→shared, prefix paddings→tokens.
16. `register_screen.dart`: maxWidth 560→`AppPageContainer`, back 40→`AppIconSize`, progress 6→token, `_select`→`LabeledSelect`.
17. `forgot_password_screen.dart` + `reset_password_screen.dart`: dedupe shared layout, icon 64→token, maxWidth→container.

## Phase 3 — Shell + navigation
18. `main_shell.dart`: wrap child in `AppPageContainer`; cap `CurvedNavigationBar` width (~560) + center on large screens.
19. `curved_navigation_bar.dart`: height 86→responsive clamp, tokenize paddings; keep blur pill.

## Phase 4 — Garage
20. `garage_screen.dart`: `_HeroCard`/`_Stat`→shared, `_CarCard` badge→`AppBadge`, list bottom 120→token, button width 220→responsive, image `16/9` keep but cap card width via container.
21. `car_detail_screen.dart`: remove dup MetricTile/ProgressMeter, tab `SizedBox(height:520)`→adaptive (Expanded/LayoutBuilder), header `16/8` keep, unify `_SpecRow`/`_DetailRow`, tokenize 40/36/48.
22. `add_car_screen.dart`: image height 200→responsive aspect, `_section`→canonical header, `_selectField`→`LabeledSelect`, tokenize 56/40/36.
23. `vin_decode_screen.dart`: `_row` fixed label width 116→flexible, tokenize 36/10/40, result header icon→`IconBadge`.

## Phase 5 — Services
24. `maintenance_screen.dart`: `_SummaryHeader`/`_metric`→shared, `_MaintenanceCard` token, FAB 52→token, car name maxWidth 140→responsive, list bottom 120→token.
25. `maintenance_detail_screen.dart`: `_metric`/`_infoCard`→shared, `_sectionSelect`→`LabeledSelect`, chip/date sizes→tokens.
26. `add_maintenance_screen.dart`: `_sectionHeader`→canonical, `_select`→`LabeledSelect`, chip/date sizes→tokens.

## Phase 6 — Health
27. `health_screen.dart`: `_BackendStatusCard`→shared, car-picker→shared sheet, 10px dot/8 progress/34 chips→tokens, maxWidth 140→responsive.

## Phase 7 — Catalog
28. `catalog_screen.dart`: year sheet height `0.55`→responsive clamp, GridView `crossAxisCount:3`→`gridColumnsFor`, dedupe `_MakesTab`/`_ModelsTab`, unify `_SpecsTab`/`_VehicleSpecsTab` card layout, list bottom 120→token.

## Phase 8 — Profile
29. `profile_screen.dart`: `_menu` rows→shared list-tile, avatar 96→token, menu icon 40→`IconBadge`, section titles→canonical, radius/border tokens.
30. `settings_screen.dart`: `_tile`→shared, `_select`→`LabeledSelect`, tokenize 18/8.
31. `security_screen.dart`: `_section`→canonical card-with-icon-header, tokenize 40/12.

## Phase 9 — Theme QA + validation
32. Visual pass in **all 3 themes** (white/black/nightOwl): contrast, Cupertino control states, border visibility, and accent legibility.
33. Large-screen check (max-width caps, centered content, no overflow) + small-phone check (no overflow, tap targets ≥44).
34. `flutter analyze` → fix all warnings/errors introduced.
35. Build smoke check (`flutter build` for one target, or `flutter run` visual) — confirm no route/behavior regressions.

---

## Validation summary
- `flutter analyze` clean.
- Manual: each screen in 3 themes; resize window / large display for max-width + reflow; small phone for overflow.
- Confirm routes/ViewModels/API untouched (`git diff` limited to presentation + theme + core/widgets).

## Risks
- Large blast radius (~21 screens + ~6 shared widgets). Mitigate by doing shared foundation (Phase 0–1) first, then screens.
- "Visuals only" discipline: avoid touching logic while refactoring widgets.
- Duplicate-class removal (car_detail) may reveal hidden imports — verify compile after Phase 1.