/// Autivo spacing scale.
///
/// Use these constants instead of magic numbers so the layout stays consistent
/// across every screen and adapts to density changes in one place.
library;

abstract class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 40;
  static const double giant = 56;

  /// Page gutter — horizontal padding used on most screens.
  static const double gutter = 20;

  static const double inputHeight = 66;
  static const double compactInputHeight = 52;
  static const double buttonHeight = 44;
  static const double tabBarHeight = 50;
  static const double datePickerHeight = 216;
  static const double inputHorizontalPadding = 16;
  static const double inputVerticalPadding = 14;
}
