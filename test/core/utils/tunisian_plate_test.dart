import 'package:autivo/core/utils/formatters.dart';
import 'package:autivo/core/utils/validators.dart';
import 'package:flutter/services.dart' show TextEditingValue, TextSelection;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Tunisian plate normalization', () {
    test('accepts canonical form', () {
      expect(normalizeTunisianPlate('241 تونس 1234'), '241 تونس 1234');
      expect(isValidTunisianPlate(' 241 تونس 1234 '), isTrue);
    });

    test('accepts 7-digit convenience forms', () {
      expect(normalizeTunisianPlate('2411234'), '241 تونس 1234');
      expect(normalizeTunisianPlate('241 1234'), '241 تونس 1234');
      expect(normalizeTunisianPlate('241-1234'), '241 تونس 1234');
      expect(formatTunisianPlate('2411234'), '241 تونس 1234');
    });

    test('rejects legacy and malformed plates', () {
      for (final bad in [
        'ABC-123',
        '123 TU 456',
        '12 تونس 3456',
        '123 تونس 456',
        '1234 تونس 567',
        '12345678',
        '',
      ]) {
        expect(normalizeTunisianPlate(bad), isNull, reason: bad);
        expect(isValidTunisianPlate(bad), isFalse, reason: bad);
        expect(Validators.licensePlate(bad), isNotNull, reason: bad);
      }
    });

    test('Validators.licensePlate accepts valid plates', () {
      expect(Validators.licensePlate('2411234'), isNull);
      expect(Validators.licensePlate('241 تونس 1234'), isNull);
    });
  });

  group('TunisianPlateInputFormatter', () {
    const formatter = TunisianPlateInputFormatter();

    TextEditingValue format(String text) => formatter.formatEditUpdate(
          const TextEditingValue(),
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );

    test('masks digits after the 3rd digit', () {
      expect(format('241').text, '241');
      expect(format('2411').text, '241 تونس 1');
      expect(format('2411234').text, '241 تونس 1234');
    });

    test('caps input at 7 digits and strips non-digits', () {
      expect(format('241123499').text, '241 تونس 1234');
      expect(format('ab241cd12ef34').text, '241 تونس 1234');
      expect(format('abc').text, isEmpty);
    });
  });
}
