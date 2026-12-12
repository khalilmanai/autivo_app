/// Autivo responsive breakpoint scale.
///
/// The app is phone-first but must stay clean and safe on large screens
/// (tablets, foldables, desktop windows). Instead of dedicated tablet layouts,
/// content reflows and is capped to a comfortable reading width and centered.
library;

import 'spacing.dart';

abstract class AppBreakpoint {
  const AppBreakpoint._();

  /// Below this width we are in compact (phone portrait) territory.
  static const double compact = 600;

  /// Between [compact] and [expanded] is medium (large phone / small tablet).
  static const double expanded = 1024;

  /// Maximum content width for reading-heavy pages on large screens.
  static const double contentMaxWidth = 720;

  /// Maximum content width for forms and auth pages on large screens.
  static const double formMaxWidth = 560;

  /// Maximum width for the floating navigation bar.
  static const double navMaxWidth = 560;

  /// Horizontal page gutter for a given width.
  static double gutterFor(double width) {
    if (width >= expanded) return AppSpacing.xxl;
    if (width >= compact) return AppSpacing.xl;
    return AppSpacing.gutter;
  }

  /// Content max width for a given available width.
  static double contentMaxWidthFor(double width, {double? maxWidth}) {
    final cap = maxWidth ?? contentMaxWidth;
    return width > cap ? cap : double.infinity;
  }

  /// Number of grid columns for a given width, clamped to [min]..[max].
  static int gridColumnsFor(
    double width, {
    int min = 1,
    int max = 3,
    double columnWidth = 180,
  }) {
    final cols = (width / columnWidth).floor();
    return cols.clamp(min, max);
  }
}