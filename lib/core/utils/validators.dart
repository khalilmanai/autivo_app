import '../../l10n/translations/strings.g.dart';
import 'formatters.dart';

class Validators {
  /// Replaces slang placeholders without relying on interpolation codegen.
  static String _format(String template, Map<String, Object> values) {
    var result = template;
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }

  static String? email(String? value) {
    if (value == null || value.isEmpty) return t.validation.emailRequired;
    if (!isValidEmail(value)) return t.validation.emailInvalid;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return t.validation.passwordRequired;
    if (value.length < 8) {
      return _format(t.validation.passwordMinLength, {'min': 8});
    }
    if (value.length > 128) {
      return _format(t.validation.passwordMaxLength, {'max': 128});
    }
    if (!RegExp('[a-z]').hasMatch(value)) {
      return t.validation.passwordLowercase;
    }
    if (!RegExp('[A-Z]').hasMatch(value)) {
      return t.validation.passwordUppercase;
    }
    if (!RegExp('[0-9]').hasMatch(value)) {
      return t.validation.passwordDigit;
    }
    if (!RegExp('[^A-Za-z0-9]').hasMatch(value)) {
      return t.validation.passwordSpecial;
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return t.validation.confirmPasswordRequired;
    }
    if (value != password) return t.validation.passwordsMismatch;
    return null;
  }

  static String? name(String? value, {String fieldName = 'Name'}) {
    if (value == null || value.isEmpty) {
      return _format(t.validation.fieldRequired, {'field': fieldName});
    }
    if (value.trim().length < 2) {
      return _format(t.validation.fieldMinLength, {
        'field': fieldName,
        'min': 2,
      });
    }
    if (value.trim().length > 40) {
      return _format(t.validation.fieldMaxLength, {
        'field': fieldName,
        'max': 40,
      });
    }
    return null;
  }

  static String? required(String? value, {String fieldName = ''}) {
    if (value == null || value.trim().isEmpty) {
      final field = fieldName.isEmpty ? t.validation.thisField : fieldName;
      return _format(t.validation.fieldRequired, {'field': field});
    }
    return null;
  }

  static String? vin(String? value) {
    if (value == null || value.isEmpty) return null;
    if (!isValidVin(value)) {
      return t.validation.vinInvalid;
    }
    return null;
  }

  static String? licensePlate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _format(t.validation.fieldRequired, {
        'field': t.garage.licensePlate,
      });
    }
    if (!isValidTunisianPlate(value)) return t.validation.plateInvalid;
    return null;
  }

  static String? mileage(String? value) {
    if (value == null || value.isEmpty) return null;
    final num = int.tryParse(value);
    if (num == null || num < 0) return t.validation.mileageInvalid;
    return null;
  }

  static String? year(String? value) {
    if (value == null || value.isEmpty) return t.validation.yearRequired;
    final num = int.tryParse(value);
    if (num == null || num < 1900 || num > 2099) {
      return _format(t.validation.yearRange, {'min': 1900, 'max': 2099});
    }
    return null;
  }

  static String? positiveNumber(String? value, {String fieldName = ''}) {
    if (value == null || value.isEmpty) return null;
    final num = double.tryParse(value);
    if (num == null || num < 0) {
      final field = fieldName.isEmpty ? t.validation.value : fieldName;
      return _format(t.validation.nonNegative, {'field': field});
    }
    return null;
  }
}

class FormValidator {
  final Map<String, String?> _errors = {};
  final Map<String, String? Function(String?)> _validators;

  FormValidator(this._validators);

  void validate(String field, String? value) {
    final validator = _validators[field];
    if (validator != null) {
      _errors[field] = validator(value);
    }
  }

  void validateAll(Map<String, String?> values) {
    _errors.clear();
    for (final entry in values.entries) {
      validate(entry.key, entry.value);
    }
  }

  bool get isValid => _errors.values.every((e) => e == null);

  String? error(String field) => _errors[field];

  Map<String, String?> get errors => Map.unmodifiable(_errors);

  void clear() => _errors.clear();
}
