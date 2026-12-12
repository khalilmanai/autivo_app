import 'package:flutter/widgets.dart';

import '../../app/theme/index.dart';

/// Centers page content and caps it to a comfortable width on large screens.
///
/// Phones are unaffected (content fills the width minus the gutter). On wider
/// windows the content is centered and clamped to [maxWidth] so text and forms
/// never stretch across an entire monitor.
class AppPageContainer extends StatelessWidget {
  const AppPageContainer({
    required this.child,
    super.key,
    this.maxWidth,
    this.padding,
    this.alignment,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cap = maxWidth ?? AppBreakpoint.contentMaxWidth;
    final gutter = AppBreakpoint.gutterFor(width);
    final effectivePadding =
        padding ?? EdgeInsets.symmetric(horizontal: gutter);

    return Align(
      alignment: alignment ?? Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width > cap ? cap : double.infinity),
        child: Padding(padding: effectivePadding, child: child),
      ),
    );
  }
}