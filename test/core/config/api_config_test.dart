import 'package:autivo/core/config/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the shipped default endpoint', () {
    test('init() accepts it and resolves the dev environment', () {
      // Regression: a mistyped port here made ApiConfig.init() throw before
      // runApp, so the app never rendered at all.
      expect(ApiConfig.init, returnsNormally);
      expect(ApiConfig.baseUrl, 'http://10.0.2.2:5000/api/v1');
      expect(ApiConfig.resolvedFrom, 'ENV=dev');
    });

    test('is an absolute http URL with a numeric port', () {
      final uri = Uri.parse(kDefaultApiBaseUrl);
      expect(uri.hasScheme, isTrue);
      expect(const ['http', 'https'], contains(uri.scheme));
      expect(uri.host, isNotEmpty);
      expect(() => uri.port, returnsNormally);
      expect(uri.port, 5000);
    });
  });

  group('base URL validation', () {
    void reject(String value) {
      expect(
        () => ApiConfig.normalizeAndValidateBaseUrl(value),
        throwsArgumentError,
        reason: 'should reject: $value',
      );
    }

    test('rejects a non-numeric port', () {
      reject('http://10.0.2.2:5s000/api/v1');
    });

    test('rejects a missing or non-http scheme', () {
      reject('10.0.2.2:5000/api/v1');
      reject('ftp://api.autivo.com');
      reject('api.autivo.com');
    });

    test('rejects an empty host', () {
      reject('http:///api/v1');
      reject('http://:5000/api/v1');
    });

    test('rejects credentials, query strings and fragments', () {
      reject('http://user:pass@api.autivo.com/api/v1');
      reject('http://api.autivo.com/api/v1?token=abc');
      reject('http://api.autivo.com/api/v1#frag');
    });

    test('rejects an empty value', () {
      reject('');
      reject('   ');
    });

    test('trims a trailing slash from the path', () {
      expect(
        ApiConfig.normalizeAndValidateBaseUrl('https://api.autivo.com/api/v1/'),
        'https://api.autivo.com/api/v1',
      );
      expect(
        ApiConfig.normalizeAndValidateBaseUrl('https://api.autivo.com/api/v1///'),
        'https://api.autivo.com/api/v1',
      );
    });

    test('leaves a valid URL otherwise untouched', () {
      expect(
        ApiConfig.normalizeAndValidateBaseUrl('http://10.0.2.2:5000/api/v1'),
        'http://10.0.2.2:5000/api/v1',
      );
      expect(
        ApiConfig.normalizeAndValidateBaseUrl('https://api.autivo.com'),
        'https://api.autivo.com',
      );
    });
  });
}
