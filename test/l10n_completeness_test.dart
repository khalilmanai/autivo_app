import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards against partially translated namespaces: every key present in the
/// English source must exist (and be non-empty) in French and Arabic too.
void main() {
  test('fr and ar expose every English translation key', () {
    final dir = Directory('lib/l10n/translations');
    final enFiles = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('_en.i18n.json'))
        .toList();

    expect(enFiles, isNotEmpty);

    for (final enFile in enFiles) {
      final base = enFile.path.replaceAll('_en.i18n.json', '');
      final en = _flatten(jsonDecode(enFile.readAsStringSync()));

      for (final locale in const ['fr', 'ar']) {
        final file = File('${base}_$locale.i18n.json');
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Missing translation file: ${file.path}',
        );

        final other = _flatten(jsonDecode(file.readAsStringSync()));

        expect(
          other.keys.toSet(),
          en.keys.toSet(),
          reason:
              '${file.path} must have exactly the keys in ${enFile.path}. '
              'Missing: ${en.keys.toSet().difference(other.keys.toSet())}, '
              'extra: ${other.keys.toSet().difference(en.keys.toSet())}',
        );

        for (final key in en.keys) {
          final value = other[key];
          expect(value, isNotNull, reason: '${file.path}: "$key" is missing');
          expect(
            value!.trim(),
            isNotEmpty,
            reason: '${file.path}: "$key" is empty',
          );
        }
      }
    }
  });
}

Map<String, String> _flatten(Object? json, [String prefix = '']) {
  final out = <String, String>{};
  if (json is! Map) return out;

  for (final entry in json.entries) {
    final key = prefix.isEmpty ? '${entry.key}' : '$prefix.${entry.key}';
    final value = entry.value;
    if (value is Map) {
      out.addAll(_flatten(value, key));
    } else {
      out[key] = value?.toString() ?? '';
    }
  }
  return out;
}
