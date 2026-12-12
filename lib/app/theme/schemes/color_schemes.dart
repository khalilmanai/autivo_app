/// Autivo Shadcn color schemes.
///
/// Three visual personalities are shipped:
///  - [lightScheme] — clean paper/ink light theme
///  - [darkScheme] — graphite "Performance Dark" theme
///  - [nightScheme] — deep indigo "Night Owl" theme
library;

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../tokens/colors.dart';

// ============================================================================
// LIGHT SCHEME
// ============================================================================

ShadColorScheme lightScheme() {
  return const ShadColorScheme(
    background: paper50,
    foreground: ink900,
    card: paper0,
    cardForeground: ink900,
    popover: paper0,
    popoverForeground: ink900,
    primary: Color(0xFF0E7490),
    primaryForeground: paper0,
    secondary: paper100,
    secondaryForeground: ink900,
    muted: paper100,
    mutedForeground: ink500,
    accent: Color(0xFFE6F7FB),
    accentForeground: Color(0xFF083344),
    destructive: Color(0xFFDC2626),
    destructiveForeground: paper0,
    border: paper200,
    input: paper200,
    ring: electric500,
    selection: Color(0x3300B8E6),
  );
}

// ============================================================================
// DARK SCHEME — "Performance Dark"
// ============================================================================

ShadColorScheme darkScheme() {
  return const ShadColorScheme(
    background: graphite900,
    foreground: Color(0xFFF5F7FA),
    card: graphite850,
    cardForeground: Color(0xFFF5F7FA),
    popover: graphite800,
    popoverForeground: Color(0xFFF5F7FA),
    primary: electric500,
    primaryForeground: graphite950,
    secondary: graphite800,
    secondaryForeground: Color(0xFFF5F7FA),
    muted: graphite800,
    mutedForeground: Color(0xFFA5B0C2),
    accent: electricDim,
    accentForeground: Color(0xFFA5F3FC),
    destructive: crimson500,
    destructiveForeground: paper0,
    border: graphite700,
    input: graphite700,
    ring: electric400,
    selection: Color(0x3300B8E6),
  );
}

// ============================================================================
// NIGHT SCHEME — "Night Owl"
// ============================================================================

ShadColorScheme nightScheme() {
  return const ShadColorScheme(
    background: night950,
    foreground: Color(0xFFF4F2FF),
    card: night900,
    cardForeground: Color(0xFFF4F2FF),
    popover: night800,
    popoverForeground: Color(0xFFF4F2FF),
    primary: nightAccent,
    primaryForeground: night950,
    secondary: night800,
    secondaryForeground: Color(0xFFF4F2FF),
    muted: night800,
    mutedForeground: Color(0xFFB5AACF),
    accent: nightAccentDim,
    accentForeground: Color(0xFFE9E2FF),
    destructive: crimson500,
    destructiveForeground: paper0,
    border: night700,
    input: night700,
    ring: nightAccent,
    selection: Color(0x33B8A9FF),
  );
}

/// Returns the scheme for a given [ThemePreference].
ShadColorScheme schemeFor(String preference) {
  switch (preference) {
    case 'white':
      return lightScheme();
    case 'nightOwl':
      return nightScheme();
    case 'black':
    default:
      return darkScheme();
  }
}

/// Returns the [Brightness] for a given scheme.
Brightness brightnessFor(ShadColorScheme scheme) {
  return scheme.background.computeLuminance() > 0.5 ? Brightness.light : Brightness.dark;
}

// Legacy aliases for code that still references the original scheme names.
ShadColorScheme automotiveLightScheme() => lightScheme();
ShadColorScheme automotiveDarkScheme() => darkScheme();
ShadColorScheme automotiveNightScheme() => nightScheme();
