import 'package:flutter/services.dart'
    show TextEditingValue, TextInputFormatter, TextSelection;
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/theme/racing_theme.dart';
import '../constants/app_constants.dart';
import '../storage/prefs_service.dart';

String _resolvedLocale(String? locale) =>
    (locale ?? PrefsService.getLanguage() ?? 'en').split(RegExp('[-_]')).first;

String formatDate(DateTime date, {String? locale}) {
  final format = DateFormat.yMMMd(_resolvedLocale(locale));
  return format.format(date);
}

String formatDateTime(DateTime date, {String? locale}) {
  final format = DateFormat.yMMMd(_resolvedLocale(locale)).add_jm();
  return format.format(date);
}

String formatShortDate(DateTime date, {String? locale}) {
  final format = DateFormat.yMd(_resolvedLocale(locale));
  return format.format(date);
}

/// Compact, locale-aware timestamp for conversation lists and chat bubbles.
/// Shows only the time for today, month/day within the current year, and a
/// short date for older messages.
String formatCompactTime(DateTime date, {String? locale}) {
  final local = date.toLocal();
  final now = DateTime.now();
  final resolved = _resolvedLocale(locale);
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    return DateFormat.jm(resolved).format(local);
  }
  if (local.year == now.year) {
    return DateFormat.MMMd(resolved).format(local);
  }
  return formatShortDate(local, locale: locale);
}

String formatCurrency(num amount, {String? currencyCode, String? locale}) {
  final resolvedCurrency = currencyCode ?? PrefsService.getCurrency() ?? 'TND';
  final format = NumberFormat.currency(
    locale: _resolvedLocale(locale),
    symbol: resolvedCurrency,
    decimalDigits: 2,
  );
  return format.format(amount);
}

String formatNumber(num value, {String? locale}) {
  final format = NumberFormat.compact(locale: _resolvedLocale(locale));
  return format.format(value);
}

String formatMileage(
  int km, {
  String? locale,
  String? distanceUnit,
  bool compact = false,
}) {
  final isMiles = (distanceUnit ?? PrefsService.getDistanceUnit()) == 'mi';
  final value = isMiles ? (km / 1.60934).round() : km;
  final resolvedLocale = _resolvedLocale(locale);
  final formatted = compact
      ? NumberFormat.compact(locale: resolvedLocale).format(value)
      : NumberFormat.decimalPattern(resolvedLocale).format(value);
  return '$formatted ${isMiles ? 'mi' : 'km'}';
}

String formatCompactNumber(int value) {
  if (value.abs() < 1000) return '$value';

  String format(double scaled, String suffix) {
    final rounded = (scaled * 10).round() / 10;
    final text = rounded == rounded.truncateToDouble()
        ? rounded.toInt().toString()
        : rounded.toStringAsFixed(1);
    return '$text$suffix';
  }

  if (value.abs() >= 1000000) {
    return format(value / 1000000, 'M');
  }
  return format(value / 1000, 'k');
}

String getStatusLabel(String status, {String? locale}) {
  final resolvedLocale = _resolvedLocale(locale);
  switch (status) {
    case 'active':
      return resolvedLocale == 'ar'
          ? 'نشط'
          : (resolvedLocale == 'fr' ? 'Actif' : 'Active');
    case 'maintenance':
      return resolvedLocale == 'ar'
          ? 'صيانة مطلوبة'
          : (resolvedLocale == 'fr'
                ? 'Maintenance requise'
                : 'Maintenance Due');
    case 'inactive':
      return resolvedLocale == 'ar'
          ? 'غير نشط'
          : (resolvedLocale == 'fr' ? 'Inactif' : 'Inactive');
    default:
      return status;
  }
}

String getFuelTypeLabel(String fuelType, {String? locale}) {
  final resolvedLocale = _resolvedLocale(locale);
  final labels = FuelTypes.labels;
  if (resolvedLocale == 'ar') {
    const arLabels = {
      'gasoline': 'بنزين',
      'diesel': 'ديزل',
      'electric': 'كهربائي',
      'hybrid': 'هجين',
      'flex_fuel': 'وقود مرن',
    };
    return arLabels[fuelType] ?? fuelType;
  }
  if (resolvedLocale == 'fr') {
    const frLabels = {
      'gasoline': 'Essence',
      'diesel': 'Diesel',
      'electric': 'Électrique',
      'hybrid': 'Hybride',
      'flex_fuel': 'Carburant flexible',
    };
    return frLabels[fuelType] ?? fuelType;
  }
  return labels[fuelType] ?? fuelType;
}

String getTransmissionLabel(String transmission, {String? locale}) {
  final resolvedLocale = _resolvedLocale(locale);
  const enLabels = {
    'manual': 'Manual',
    'automatic': 'Automatic',
    'cvt': 'CVT',
    'dct': 'DCT',
  };
  const frLabels = {
    'manual': 'Manuelle',
    'automatic': 'Automatique',
    'cvt': 'CVT',
    'dct': 'DCT',
  };
  const arLabels = {
    'manual': 'يدوي',
    'automatic': 'أوتوماتيكي',
    'cvt': 'CVT',
    'dct': 'DCT',
  };
  final labels = resolvedLocale == 'ar'
      ? arLabels
      : (resolvedLocale == 'fr' ? frLabels : enLabels);
  return labels[transmission] ?? transmission.capitalize();
}

String getPartStatusLabel(String status, {String? locale}) {
  final resolvedLocale = _resolvedLocale(locale);
  if (resolvedLocale == 'ar') {
    const arLabels = {
      'original': 'أصلي',
      'replaced': 'مستبدل',
      'serviced': 'مخدوم',
      'worn': 'بالي',
      'damaged': 'تالف',
    };
    return arLabels[status] ?? status;
  }
  if (resolvedLocale == 'fr') {
    const frLabels = {
      'original': 'Origine',
      'replaced': 'Remplacé',
      'serviced': 'Entretenu',
      'worn': 'Usé',
      'damaged': 'Endommagé',
    };
    return frLabels[status] ?? status;
  }
  return PartStatuses.labels[status] ?? status;
}

String getMaintenanceTypeLabel(String type, {String? locale}) {
  final resolvedLocale = _resolvedLocale(locale);
  if (resolvedLocale == 'ar') {
    const arLabels = {
      'maintenance': 'صيانة',
      'repair': 'إصلاح',
      'paint': 'دهان',
      'accident': 'حادث',
      'fuel': 'وقود',
      'document': 'وثائق',
      'inspection': 'فحص',
      'modification': 'تعديل',
      'tires': 'إطارات',
      'battery': 'بطارية',
      'electrical': 'كهرباء',
    };
    return arLabels[type] ?? type;
  }
  if (resolvedLocale == 'fr') {
    const frLabels = {
      'maintenance': 'Maintenance',
      'repair': 'Réparation',
      'paint': 'Peinture',
      'accident': 'Accident',
      'fuel': 'Carburant',
      'document': 'Document',
      'inspection': 'Inspection',
      'modification': 'Modification',
      'tires': 'Pneus',
      'battery': 'Batterie',
      'electrical': 'Électrique',
    };
    return frLabels[type] ?? type;
  }
  return MaintenanceTypes.labels[type] ?? type;
}

String getPartLabel(String partId, {String? locale}) {
  final resolvedLocale = _resolvedLocale(locale);
  if (resolvedLocale == 'ar') {
    const arLabels = {
      'engine': 'المحرك',
      'battery': 'البطارية',
      'alternator': 'المولد',
      'radiator': 'الردياتير',
      'air-filter': 'فلتر الهواء',
      'oil-filter': 'فلتر الزيت',
      'belts': 'الأحزمة',
      'transmission': 'ناقل الحركة',
      'front-left-brake': 'فرامل أمامي يسار',
      'front-right-brake': 'فرامل أمامي يمين',
      'rear-left-brake': 'فرامل خلفي يسار',
      'rear-right-brake': 'فرامل خلفي يمين',
      'front-left-suspension': 'تعليق أمامي يسار',
      'front-right-suspension': 'تعليق أمامي يمين',
      'rear-left-suspension': 'تعليق خلفي يسار',
      'rear-right-suspension': 'تعليق خلفي يمين',
      'front-left-tire': 'إطار أمامي يسار',
      'front-right-tire': 'إطار أمامي يمين',
      'rear-left-tire': 'إطار خلفي يسار',
      'rear-right-tire': 'إطار خلفي يمين',
      'exhaust': 'العادم',
      'fuel-system': 'نظام الوقود',
      'cooling': 'نظام التبريد',
      'steering': 'التوجيه',
      'headlights': 'المصابيح الأمامية',
      'tail-lights': 'المصابيح الخلفية',
      'body-front': 'الهيكل الأمامي',
      'body-rear': 'الهيكل الخلفي',
      'interior': 'الداخلية',
      'electrical': 'النظام الكهربائي',
    };
    return arLabels[partId] ?? partId;
  }
  if (resolvedLocale == 'fr') {
    const frLabels = {
      'engine': 'Moteur',
      'battery': 'Batterie',
      'alternator': 'Alternateur',
      'radiator': 'Radiateur',
      'air-filter': 'Filtre à air',
      'oil-filter': 'Filtre à huile',
      'belts': 'Courroies',
      'transmission': 'Transmission',
      'front-left-brake': 'Frein AV G',
      'front-right-brake': 'Frein AV D',
      'rear-left-brake': 'Frein AR G',
      'rear-right-brake': 'Frein AR D',
      'front-left-suspension': 'Suspension AV G',
      'front-right-suspension': 'Suspension AV D',
      'rear-left-suspension': 'Suspension AR G',
      'rear-right-suspension': 'Suspension AR D',
      'front-left-tire': 'Pneu AV G',
      'front-right-tire': 'Pneu AV D',
      'rear-left-tire': 'Pneu AR G',
      'rear-right-tire': 'Pneu AR D',
      'exhaust': 'Échappement',
      'fuel-system': 'Système carburant',
      'cooling': 'Refroidissement',
      'steering': 'Direction',
      'headlights': 'Phares',
      'tail-lights': 'Feux arrière',
      'body-front': 'Carrosserie AV',
      'body-rear': 'Carrosserie AR',
      'interior': 'Intérieur',
      'electrical': 'Électrique',
    };
    return frLabels[partId] ?? partId;
  }
  return ValidPartIds.labels[partId] ?? partId;
}

String getPartGroup(String partId) =>
    ValidPartIds.groups[partId] ?? 'engineParts';

int calculateHealthScore(List<Map<String, dynamic>> parts) {
  if (parts.isEmpty) return 100;

  int score = 100;
  for (final part in parts) {
    final status = part['status'] as String? ?? 'original';
    switch (status) {
      case 'original':
        break;
      case 'replaced':
      case 'serviced':
        score -= 2;
      case 'worn':
        score -= 10;
      case 'damaged':
        score -= 25;
    }
  }
  return score.clamp(0, 100);
}

String getHealthLabel(int score, {String? locale}) {
  final resolvedLocale = _resolvedLocale(locale);
  if (score >= 90) {
    return resolvedLocale == 'ar'
        ? 'ممتاز'
        : (resolvedLocale == 'fr' ? 'Excellent' : 'Excellent');
  }
  if (score >= 75) {
    return resolvedLocale == 'ar'
        ? 'جيد'
        : (resolvedLocale == 'fr' ? 'Bon' : 'Good');
  }
  if (score >= 50) {
    return resolvedLocale == 'ar'
        ? 'مقبول'
        : (resolvedLocale == 'fr' ? 'Moyen' : 'Fair');
  }
  return resolvedLocale == 'ar'
      ? 'ضعيف'
      : (resolvedLocale == 'fr' ? 'Mauvais' : 'Poor');
}

Color getHealthColor(int score) {
  if (score >= 90) return StatusColors.active;
  if (score >= 75) return StatusColors.maintenance;
  if (score >= 50) return StatusColors.worn;
  return StatusColors.damaged;
}

bool isValidEmail(String email) {
  return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
}

bool isStrongPassword(String password) {
  if (password.length < 8 || password.length > 128) return false;
  if (!RegExp('[a-z]').hasMatch(password)) return false;
  if (!RegExp('[A-Z]').hasMatch(password)) return false;
  if (!RegExp('[0-9]').hasMatch(password)) return false;
  if (!RegExp('[^A-Za-z0-9]').hasMatch(password)) return false;
  return true;
}

bool isValidVin(String vin) {
  final normalized = vin.trim().toUpperCase();
  if (normalized.length != 17) return false;
  if (!RegExp(r'^[A-Z0-9]+$').hasMatch(normalized)) return false;
  if (RegExp('[IOQ]').hasMatch(normalized)) return false;
  return true;
}

final RegExp _tunisianPlateRegExp = RegExp(r'^(\d{3}) تونس (\d{4})$');

/// Returns the official Tunisian plate `XXX تونس XXXX`, or `null` if invalid.
///
/// Convenience inputs like `2411234`, `241 1234`, `241-1234`, or a canonical
/// `241 تونس 1234` all normalize to `241 تونس 1234`.
String? normalizeTunisianPlate(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final canonical = _tunisianPlateRegExp.firstMatch(trimmed);
  if (canonical != null) {
    return '${canonical.group(1)} تونس ${canonical.group(2)}';
  }

  // Reject malformed values that contain letters (e.g. "123 TU 456" or a
  // misplaced "تونس"). Only pure digit/separator convenience forms may pass.
  if (RegExp(r'[^\d\s\-.]').hasMatch(trimmed)) return null;

  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.length != 7) return null;
  return '${digits.substring(0, 3)} تونس ${digits.substring(3)}';
}

bool isValidTunisianPlate(String? raw) => normalizeTunisianPlate(raw) != null;

String formatTunisianPlate(String raw) =>
    normalizeTunisianPlate(raw) ?? raw.trim();

/// Formats 7 typed digits into the official `XXX تونس XXXX` plate mask.
class TunisianPlateInputFormatter extends TextInputFormatter {
  const TunisianPlateInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final limited = digits.length > 7 ? digits.substring(0, 7) : digits;
    final text = limited.length <= 3
        ? limited
        : '${limited.substring(0, 3)} تونس ${limited.substring(3)}';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

extension StringExtensions on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String toTitleCase() => split(' ').map((w) => w.capitalize()).join(' ');
}
