/// Backward-compatible shim over the modular design system.
///
/// Widgets that previously imported `app/theme/racing_theme.dart` directly
/// continue to work. All values are sourced from the modular token files so
/// there is a single source of truth.
library;

import 'package:shadcn_ui/shadcn_ui.dart';

import 'schemes/color_schemes.dart';

export 'schemes/color_schemes.dart';
export 'theme_data.dart';
export 'tokens/colors.dart';
export 'tokens/elevation.dart';
export 'tokens/gradients.dart';
export 'tokens/motion.dart';
export 'tokens/radius.dart';
export 'tokens/spacing.dart';
export 'tokens/typography.dart';

// Legacy aliases kept for code that imports this file directly.
ShadColorScheme automotiveLightScheme() => lightScheme();
ShadColorScheme automotiveDarkScheme() => darkScheme();
ShadColorScheme automotiveNightScheme() => nightScheme();
