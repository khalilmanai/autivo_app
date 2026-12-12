import 'package:autivo/core/utils/validators.dart';
import 'package:autivo/l10n/translations/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('validators return localized English messages by default', () {
    expect(Validators.email(null), 'Email is required');
    expect(Validators.email('not-an-email'), isNotNull);
    expect(Validators.password('short'), contains('at least'));
    expect(Validators.confirmPassword('a', 'b'), 'Passwords do not match');
    expect(Validators.required(null, fieldName: 'Email'), 'Email is required');
    expect(Validators.year('1800'), contains('1900'));
    expect(Validators.mileage('-1'), contains('non-negative'));
  });

  test('validators follow the active locale', () async {
    await LocaleSettings.setLocale(AppLocale.fr);
    expect(Validators.email(null), "L'email est obligatoire");
    expect(Validators.confirmPassword('a', 'b'), isNotEmpty);

    await LocaleSettings.setLocale(AppLocale.ar);
    expect(Validators.email(null), 'البريد الإلكتروني مطلوب');

    await LocaleSettings.setLocale(AppLocale.en);
    expect(Validators.email(null), 'Email is required');
  });
}
