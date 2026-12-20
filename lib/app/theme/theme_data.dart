/// ShadThemeData builders for Autivo.
///
/// Composes a [ShadThemeData] from a [ShadColorScheme] using grouped surfaces,
/// restrained corners, and control sizing aligned with Cupertino conventions.
library;

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'schemes/color_schemes.dart';
import 'tokens/radius.dart';
import 'tokens/spacing.dart';

/// Builds a complete [ShadThemeData] from a [ShadColorScheme].
ShadThemeData buildThemeData(ShadColorScheme scheme) {
  final brightness = brightnessFor(scheme);
  final base = ShadThemeData(colorScheme: scheme, brightness: brightness);
  final textTheme = ShadTextTheme(
    family: 'CupertinoSystemText',
    h1: const TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.9,
      height: 1.15,
    ),
    h2: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    h3: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.35,
      height: 1.25,
    ),
    h4: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      height: 1.3,
    ),
    large: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.15,
      height: 1.35,
    ),
    p: const TextStyle(fontSize: 15, height: 1.45),
    small: const TextStyle(fontSize: 13, height: 1.35),
    muted: TextStyle(fontSize: 13, color: scheme.mutedForeground, height: 1.4),
  );

  return base.copyWith(
    textTheme: textTheme,
    radius: const BorderRadius.all(Radius.circular(AppRadius.md)),
    primaryButtonTheme: ShadButtonTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.primaryForeground,
      hoverBackgroundColor: Color.alphaBlend(
        scheme.primaryForeground.withValues(alpha: 0.08),
        scheme.primary,
      ),
      height: AppSpacing.buttonHeight,
    ),
    secondaryButtonTheme: ShadButtonTheme(
      backgroundColor: scheme.secondary,
      foregroundColor: scheme.secondaryForeground,
      height: AppSpacing.buttonHeight,
    ),
    destructiveButtonTheme: ShadButtonTheme(
      backgroundColor: scheme.destructive,
      foregroundColor: scheme.destructiveForeground,
      height: AppSpacing.buttonHeight,
    ),
    outlineButtonTheme: ShadButtonTheme(
      backgroundColor: const Color(0x00000000),
      foregroundColor: scheme.foreground,
      height: AppSpacing.buttonHeight,
    ),
    ghostButtonTheme: ShadButtonTheme(
      backgroundColor: const Color(0x00000000),
      hoverBackgroundColor: scheme.accent.withValues(alpha: 0.55),
      foregroundColor: scheme.foreground,
      height: AppSpacing.buttonHeight,
    ),
    cardTheme: ShadCardTheme(
      backgroundColor: scheme.card,
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: const BorderRadius.all(Radius.circular(AppRadius.md)),
      border: ShadBorder.all(
        color: scheme.border,
        radius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    inputTheme: ShadInputTheme(
      decoration: ShadDecoration(
        border: ShadBorder.all(
          color: scheme.border,
          radius: BorderRadius.circular(AppRadius.sm),
        ),
        focusedBorder: ShadBorder.all(
          color: scheme.ring,
          width: 1.5,
          radius: BorderRadius.circular(AppRadius.sm),
        ),
        errorBorder: ShadBorder.all(
          color: scheme.destructive,
          radius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.inputHorizontalPadding,
        vertical: AppSpacing.inputVerticalPadding,
      ),
      constraints: const BoxConstraints(
        minHeight: AppSpacing.compactInputHeight,
      ),
    ),
    primaryDialogTheme: ShadDialogTheme(
      backgroundColor: scheme.card,
      radius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
      border: Border.all(color: scheme.border),
    ),
    alertDialogTheme: ShadDialogTheme(
      backgroundColor: scheme.card,
      radius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
      border: Border.all(color: scheme.border),
    ),
    sheetTheme: ShadSheetTheme(
      backgroundColor: scheme.card,
      radius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      border: Border.all(color: scheme.border),
    ),
  );
}

/// Light theme.
ShadThemeData lightTheme() => buildThemeData(lightScheme());

/// Dark "Performance" theme.
ShadThemeData darkTheme() => buildThemeData(darkScheme());

/// Night "Owl" theme.
ShadThemeData nightTheme() => buildThemeData(nightScheme());

/// Backward-compatible aliases.
ShadThemeData buildLightTheme() => lightTheme();
ShadThemeData buildDarkTheme() => darkTheme();
ShadThemeData buildNightTheme() => nightTheme();

/// Resolves a [ShadThemeData] from a persisted preference name.
ShadThemeData themeForPreference(String preference) =>
    buildThemeData(schemeFor(preference));
