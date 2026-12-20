import 'package:flutter/widgets.dart';

import '../../l10n/translations/strings.g.dart';
import '../constants/app_constants.dart';
import '../storage/prefs_service.dart';

class LocaleController extends ChangeNotifier {
  Locale _locale;
  String _distanceUnit;
  String _currency;

  LocaleController({Locale? locale})
    : _locale = locale ?? _getPersistedLocale(),
      _distanceUnit = _getPersistedDistanceUnit(),
      _currency = _getPersistedCurrency() {
    _applyLocaleLocaleSettings();
  }

  Locale get locale => _locale;
  String get distanceUnit => _distanceUnit;
  String get currency => _currency;

  static Locale _getPersistedLocale() {
    final code = PrefsService.getLanguage();
    if (code != null && SupportedLanguages.codes.contains(code)) {
      return Locale(code);
    }
    return const Locale('en');
  }

  static String _getPersistedDistanceUnit() {
    final unit = PrefsService.getDistanceUnit();
    return unit == 'mi' ? 'mi' : 'km';
  }

  static String _getPersistedCurrency() {
    final currency = PrefsService.getCurrency();
    return const ['TND', 'EUR', 'USD'].contains(currency) ? currency! : 'TND';
  }

  /// Applies the locale to slang's [LocaleSettings].
  ///
  /// Non-default locales are generated as deferred imports, so we must use
  /// the async API, which loads the deferred translation library first.
  Future<void> _applyLocaleLocaleSettings() async {
    await LocaleSettings.setLocaleRaw(_locale.languageCode);
  }

  Future<void> setLocale(Locale locale) async {
    await updatePreferences(language: locale.languageCode);
  }

  Future<void> updatePreferences({
    String? language,
    String? distanceUnit,
    String? currency,
  }) async {
    final nextLanguage = language ?? _locale.languageCode;
    final nextDistanceUnit = distanceUnit ?? _distanceUnit;
    final nextCurrency = currency ?? _currency;

    if (!SupportedLanguages.codes.contains(nextLanguage)) {
      throw ArgumentError.value(language, 'language', 'Unsupported language');
    }
    if (nextDistanceUnit != 'km' && nextDistanceUnit != 'mi') {
      throw ArgumentError.value(
        distanceUnit,
        'distanceUnit',
        'Unsupported distance unit',
      );
    }
    if (!const ['TND', 'EUR', 'USD'].contains(nextCurrency)) {
      throw ArgumentError.value(currency, 'currency', 'Unsupported currency');
    }

    final localeChanged = nextLanguage != _locale.languageCode;
    final preferencesChanged =
        localeChanged ||
        nextDistanceUnit != _distanceUnit ||
        nextCurrency != _currency;
    if (!preferencesChanged) return;

    if (language != null) await PrefsService.setLanguage(nextLanguage);
    if (distanceUnit != null) {
      await PrefsService.setDistanceUnit(nextDistanceUnit);
    }
    if (currency != null) await PrefsService.setCurrency(nextCurrency);
    if (localeChanged) await LocaleSettings.setLocaleRaw(nextLanguage);

    _locale = Locale(nextLanguage);
    _distanceUnit = nextDistanceUnit;
    _currency = nextCurrency;
    notifyListeners();
  }
}
