import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/index.dart';
import '../storage/prefs_service.dart';

/// The three shipped visual personalities.
enum ThemePreference {
  white,
  black,
  nightOwl,
}

/// Owns the active [ThemePreference] and persists it across launches.
class ThemeController extends ChangeNotifier {
  ThemeController({ThemePreference? preference})
      : _preference = preference ?? _readPersistedPreference();

  ThemePreference _preference;
  ShadThemeData? _themeDataCache;

  ThemePreference get preference => _preference;

  Brightness get brightness => switch (_preference) {
        ThemePreference.white => Brightness.light,
        ThemePreference.black || ThemePreference.nightOwl => Brightness.dark,
      };

  bool get isDark => brightness == Brightness.dark;

  ShadThemeData get themeData => _themeDataCache ??= _compose(_preference);

  static ThemePreference _readPersistedPreference() {
    final name = PrefsService.getThemeName();
    for (final p in ThemePreference.values) {
      if (p.name == name) return p;
    }
    return ThemePreference.black;
  }

  Future<void> setPreference(ThemePreference preference) async {
    if (_preference == preference) return;
    _preference = preference;
    await PrefsService.setThemeName(preference.name);
    _themeDataCache = _compose(preference);
    notifyListeners();
  }

  static ShadThemeData _compose(ThemePreference preference) => switch (preference) {
        ThemePreference.white => lightTheme(),
        ThemePreference.black => darkTheme(),
        ThemePreference.nightOwl => nightTheme(),
      };
}
