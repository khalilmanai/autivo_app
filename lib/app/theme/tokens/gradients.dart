/// Autivo gradient definitions.
library;

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'colors.dart';

abstract class AppGradients {
  const AppGradients._();

  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electric500, electric400],
  );

  static const LinearGradient performance = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet500, electric500],
  );

  static const LinearGradient midnightRamp = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomCenter,
    colors: [graphite900, graphite950, Color(0xFF0A1B2A)],
  );

  static const LinearGradient success = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [jade500, electric500],
  );

  static const LinearGradient warning = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [amber600, amber400],
  );

  static const LinearGradient danger = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [crimson500, amber500],
  );

  static LinearGradient surfaceWash(ShadColorScheme scheme) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          scheme.background,
          Color.alphaBlend(scheme.primary.withValues(alpha: 0.05), scheme.background),
          scheme.background,
        ],
      );

  static LinearGradient subtleBorder(ShadColorScheme scheme) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          scheme.primary.withValues(alpha: 0.38),
          scheme.ring.withValues(alpha: 0.12),
        ],
      );

  static LinearGradient glass(ShadColorScheme scheme) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          scheme.card.withValues(alpha: 0.92),
          scheme.popover.withValues(alpha: 0.72),
        ],
      );
}
