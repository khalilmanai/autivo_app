import '../config/api_config.dart';

String? resolveMediaUrl(String? image) {
  final value = image?.trim();
  if (value == null || value.isEmpty) return null;

  final imageUri = Uri.tryParse(value);
  if (imageUri == null || imageUri.path.isEmpty) return null;

  final apiUri = Uri.parse(ApiConfig.baseUrl);
  final apiOrigin = Uri(
    scheme: apiUri.scheme,
    host: apiUri.host,
    port: apiUri.hasPort ? apiUri.port : null,
  );

  if (imageUri.hasScheme) {
    if (imageUri.scheme != 'http' && imageUri.scheme != 'https') return null;
    if (!_isLoopback(imageUri.host)) return imageUri.toString();

    return Uri(
      scheme: apiOrigin.scheme,
      host: apiOrigin.host,
      port: apiOrigin.hasPort ? apiOrigin.port : null,
      path: imageUri.path,
      query: imageUri.hasQuery ? imageUri.query : null,
      fragment: imageUri.hasFragment ? imageUri.fragment : null,
    ).toString();
  }

  if (imageUri.hasAuthority) {
    return imageUri.replace(scheme: apiOrigin.scheme).toString();
  }

  return apiOrigin.resolveUri(imageUri).toString();
}

bool _isLoopback(String host) =>
    host == 'localhost' || host == '127.0.0.1' || host == '::1';
