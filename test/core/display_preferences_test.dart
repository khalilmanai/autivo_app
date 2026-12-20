import 'package:autivo/core/storage/prefs_service.dart';
import 'package:autivo/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  test(
    'formatters follow persisted language, distance, and currency',
    () async {
      await PrefsService.setLanguage('fr');
      await PrefsService.setDistanceUnit('mi');
      await PrefsService.setCurrency('EUR');

      expect(formatMileage(16), '10 mi');
      expect(formatCurrency(12), contains('EUR'));
      expect(getStatusLabel('active'), 'Actif');
      expect(getFuelTypeLabel('gasoline'), 'Essence');
    },
  );

  test('formatters retain explicit display overrides', () async {
    await PrefsService.setLanguage('fr');
    await PrefsService.setDistanceUnit('mi');
    await PrefsService.setCurrency('EUR');

    expect(formatMileage(1609, distanceUnit: 'km'), endsWith('km'));
    expect(formatCurrency(12, currencyCode: 'USD'), contains('USD'));
    expect(getStatusLabel('active', locale: 'en'), 'Active');
  });
}
