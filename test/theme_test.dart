import 'package:autivo/app/theme/index.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Cupertino design system', () {
    test('ships three coherent color schemes', () {
      final light = automotiveLightScheme();
      final dark = automotiveDarkScheme();
      final night = automotiveNightScheme();

      expect(light.background, isNotNull);
      expect(dark.background, graphite900);
      expect(dark.primary, accentCyan);
      expect(night.primary, isNotNull);
    });

    test('status palette is brightness-aware', () {
      final dark = statusColorsFor(Brightness.dark);
      final light = statusColorsFor(Brightness.light);

      for (final key in [
        'original',
        'replaced',
        'serviced',
        'worn',
        'damaged',
      ]) {
        expect(dark[key], isNotNull);
        expect(light[key], isNotNull);
      }
      expect(dark['original'], isNot(light['original']));
    });

    test('themes compose core theme data', () {
      for (final theme in [
        buildLightTheme(),
        buildDarkTheme(),
        buildNightTheme(),
      ]) {
        expect(theme, isA<ShadThemeData>());
        expect(theme.colorScheme, isNotNull);
        expect(theme.textTheme, isNotNull);
      }
    });
  });
}
