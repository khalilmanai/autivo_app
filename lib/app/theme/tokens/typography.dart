/// Autivo typography scale.
///
/// Uses Flutter's platform-mapped Cupertino system text family.
library;

import 'package:flutter/widgets.dart';

/// Font family used throughout the app. Flutter maps this to the native
/// system font on iOS and an appropriate platform fallback elsewhere.
const String appFontFamily = 'CupertinoSystemText';

/// Returns a platform-system [TextStyle] based on the provided style.
TextStyle appTextStyle({
  required TextStyle base,
  required FontWeight weight,
  double? fontSize,
  Color? color,
  double? letterSpacing,
  FontStyle fontStyle = FontStyle.normal,
}) {
  return base.copyWith(
    fontFamily: appFontFamily,
    fontWeight: weight,
    fontSize: fontSize,
    color: color,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );
}

/// Returns [base] with tabular lining figures so metrics, costs, and
/// countdowns align cleanly without horizontal jitter.
TextStyle tabularStyle(TextStyle base) =>
    base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// Heading sizes.
class AppTextScale {
  const AppTextScale._();

  static const double h1 = 32;
  static const double h2 = 24;
  static const double h3 = 20;
  static const double h4 = 18;
  static const double large = 16;
  static const double base = 14;
  static const double small = 12;
  static const double muted = 11;
  static const double caption = 10;
}
