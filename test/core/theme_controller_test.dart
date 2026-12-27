import 'package:autivo/app/theme/index.dart';
import 'package:autivo/core/localization/theme_controller.dart';
import 'package:autivo/core/storage/prefs_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  test(
    'applies theme changes immediately and persists the selection',
    () async {
      final controller = ThemeController(preference: ThemePreference.black);
      var notifications = 0;
      controller.addListener(() => notifications++);

      final update = controller.setPreference(ThemePreference.white);

      expect(controller.preference, ThemePreference.white);
      expect(
        controller.themeData.colorScheme.background,
        lightScheme().background,
      );
      expect(notifications, 1);

      await update;

      expect(PrefsService.getThemeName(), ThemePreference.white.name);
      controller.dispose();
    },
  );
}
