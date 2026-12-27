/// Autivo design system color palette.
///
/// All colors are defined as constants so they can be used in const contexts
/// (e.g. `const BoxDecoration(color: AppColors.primary)`).
library;

import 'package:flutter/widgets.dart';

// ============================================================================
// BRAND PALETTE — "Performance"
// ============================================================================

/// Deep graphite surfaces (dark scheme base).
const Color graphite950 = Color(0xFF070910);
const Color graphite900 = Color(0xFF0B0F17);
const Color graphite850 = Color(0xFF10151F);
const Color graphite800 = Color(0xFF161C28);
const Color graphite700 = Color(0xFF202939);
const Color graphite600 = Color(0xFF2D3A4F);
const Color graphite500 = Color(0xFF45556F);

/// Electric Cyan — signature accent.
const Color electric400 = Color(0xFF3CDFFF);
const Color electric500 = Color(0xFF00B8E6);
const Color electric600 = Color(0xFF0095BD);
const Color electric700 = Color(0xFF006A8A);
const Color electricDim = Color(0xFF0A2A35);

/// Amber — secondary accent / warnings.
const Color amber400 = Color(0xFFFFBF47);
const Color amber500 = Color(0xFFF5A623);
const Color amber600 = Color(0xFFD48806);
const Color amberDim = Color(0xFF33260A);

/// Status colors.
const Color jade500 = Color(0xFF2FBF71);
const Color jadeDim = Color(0xFF0D2B1C);
const Color crimson500 = Color(0xFFE5484D);
const Color crimsonDim = Color(0xFF321216);
const Color violet500 = Color(0xFF8B7CFF);

/// Light-scheme neutrals.
const Color paper0 = Color(0xFFFFFFFF);
const Color paper50 = Color(0xFFF7F8FA);
const Color paper100 = Color(0xFFF0F2F5);
const Color paper200 = Color(0xFFE4E7EC);
const Color paper300 = Color(0xFFCDD4DE);
const Color ink900 = Color(0xFF111827);
const Color ink700 = Color(0xFF374151);
const Color ink500 = Color(0xFF6B7280);
const Color ink300 = Color(0xFF9CA3AF);
const Color ink100 = Color(0xFFF3F4F6);

/// Night-owl palette (deep indigo/purple dark scheme).
const Color night950 = Color(0xFF0B0814);
const Color night900 = Color(0xFF110E1F);
const Color night800 = Color(0xFF1A1630);
const Color night700 = Color(0xFF272147);
const Color nightAccent = Color(0xFFB8A9FF);
const Color nightAccentDim = Color(0xFF2A2445);

// ============================================================================
// SEMANTIC ALIASES
// ============================================================================

/// Backwards-compatible top-level aliases for the existing codebase.
const Color primary500 = electric500;
const Color primary600 = electric600;
const Color primary400 = electric400;
const Color primary700 = electric700;
const Color primaryLight = electricDim;
const Color primaryDark = electric700;
const Color signalGreen = jade500;
const Color signalAmber = amber500;
const Color signalRed = crimson500;
const Color haze = graphite500;
const Color accentCyan = electric500;
const Color accentViolet = violet500;
const Color racingGreen = jade500;
const Color racingOrange = amber500;
const Color racingRed = crimson500;
const Color racingYellow = amber500;
const Color racingIndigo = violet500;

/// Brightness-aware status color map. Keys match the status strings used in
/// the domain layer (e.g. `active`, `maintenance`, `replaced`, `damaged`).
Map<String, Color> statusColorsFor(Brightness brightness) {
  if (brightness == Brightness.dark) {
    return const {
      'active': jade500,
      'maintenance': amber500,
      'inactive': ink500,
      'original': jade500,
      'replaced': electric500,
      'serviced': violet500,
      'worn': Color(0xFFFB923C),
      'damaged': crimson500,
      'accepted': jade500,
      'pending': amber500,
    };
  }
  return const {
    'active': Color(0xFF059669),
    'maintenance': Color(0xFFB45309),
    'inactive': Color(0xFF64748B),
    'original': Color(0xFF059669),
    'replaced': Color(0xFF2563EB),
    'serviced': Color(0xFF7C3AED),
    'worn': Color(0xFFEA580C),
    'damaged': Color(0xFFDC2626),
    'accepted': Color(0xFF059669),
    'pending': Color(0xFFB45309),
  };
}

/// Vehicle / part status colors.
class StatusColors {
  const StatusColors._();

  static const Color active = jade500;
  static const Color maintenance = amber500;
  static const Color inactive = ink500;
  static const Color original = jade500;
  static const Color replaced = electric500;
  static const Color serviced = violet500;
  static const Color worn = Color(0xFFFB923C);
  static const Color damaged = crimson500;
}
