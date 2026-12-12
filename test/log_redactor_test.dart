import 'package:autivo/core/network/log_redactor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('redactSensitive', () {
    test('leaves ordinary log lines untouched', () {
      const input = 'GET /api/v1/cars 200 - 12ms';
      expect(redactSensitive(input), input);
    });

    test('returns empty input unchanged', () {
      expect(redactSensitive(''), '');
    });

    test('redacts an Authorization header to the end of the line', () {
      const input = '  authorization: Bearer abc.def.ghi123';
      expect(
        redactSensitive(input),
        '  authorization: [REDACTED]',
      );
    });

    test('redacts cookies and set-cookie headers', () => expect(
      redactSensitive('set-cookie: sid=deadbeef; HttpOnly'),
      'set-cookie: [REDACTED]',
    ));

    test('redacts a JSON password without touching neighbouring keys', () {
      const input = '{"email":"a@b.com","password":"hunter2"}';
      expect(
        redactSensitive(input),
        '{"email":"a@b.com","password":[REDACTED]}',
      );
    });

    test('redacts camelCase and snake_case tokens', () {
      expect(
        redactSensitive('{"accessToken":"aaa","refreshToken":"bbb"}'),
        '{"accessToken":[REDACTED],"refreshToken":[REDACTED]}',
      );
      expect(
        redactSensitive('access_token=aaa&refresh_token=bbb'),
        'access_token=[REDACTED]&refresh_token=[REDACTED]',
      );
    });

    test('redacts OTP codes in a query string', () {
      expect(
        redactSensitive('/reset?email=a@b.com&otp=123456'),
        '/reset?email=a@b.com&otp=[REDACTED]',
      );
    });

    test('does not redact keys that merely end in a sensitive word', () {
      expect(redactSensitive('statusCode: 200'), 'statusCode: 200');
      expect(redactSensitive('tokenCount: 3'), 'tokenCount: 3');
    });

    test('redacts each occurrence on its own line', () {
      const input = 'password: one\nauthorization: two\nok: three';
      expect(
        redactSensitive(input),
        'password: [REDACTED]\nauthorization: [REDACTED]\nok: three',
      );
    });
  });
}
