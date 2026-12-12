/// Redacts credentials from text that is about to be written to a debug log.
///
/// Debug builds wire up Dio's `LogInterceptor`, which dumps request headers and
/// bodies verbatim. That is exactly what you want while developing — and
/// exactly what you do not want on a tester's device, in a bug report, or in a
/// CI log archive. Redaction happens at the sink so no call site can forget it.
library;

/// Keys whose value runs to the end of the line: bearer tokens, cookies and
/// session headers contain spaces and separators that are not structural.
const _lineKeys = [
  'authorization',
  'proxy-authorization',
  'cookie',
  'set-cookie',
];

/// Keys whose value is a single bounded token: JSON bodies and query strings.
/// Both camelCase and snake_case are listed because `\b` treats `_` as a word
/// character, so `access_token` is not matched by the pattern for `accessToken`.
const _valueKeys = [
  // Passwords
  'password',
  'currentPassword',
  'current_password',
  'newPassword',
  'new_password',
  // Tokens
  'accessToken',
  'access_token',
  'refreshToken',
  'refresh_token',
  'idToken',
  'id_token',
  'token',
  'auth_token',
  // OTP / reset flow
  'resetTicket',
  'reset_ticket',
  'otp',
  'code',
];

final _linePattern = RegExp(
  '"?\\b(?:${_lineKeys.join('|')})\\b"?\\s*[:=]\\s*(.+)',
  caseSensitive: false,
);

final _valuePattern = RegExp(
  '"?\\b(?:${_valueKeys.join('|')})\\b"?\\s*[:=]\\s*'
  '("[^"]*"|\'[^\']*\'|[^\\s,}&?]+)',
  caseSensitive: false,
);

/// Replaces only the value, keeping the key and its separator readable.
String redactSensitive(String input) {
  if (input.isEmpty) return input;

  final withoutHeaders = input.replaceAllMapped(_linePattern, _redactMatch);
  return withoutHeaders.replaceAllMapped(_valuePattern, _redactMatch);
}

String _redactMatch(Match match) {
  final full = match[0]!;
  final value = match[1]!;
  return '${full.substring(0, full.length - value.length)}[REDACTED]';
}
