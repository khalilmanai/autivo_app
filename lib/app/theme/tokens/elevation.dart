/// Autivo elevation / shadow tokens.
library;

import 'package:flutter/widgets.dart';

abstract class AppElevation {
  const AppElevation._();

  static const double cardBlur = 20;
  static const double heroBlur = 36;

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x40000000), blurRadius: cardBlur, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x66000000), blurRadius: heroBlur, offset: Offset(0, 16)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 12)),
  ];

  static const List<BoxShadow> none = [];
}
