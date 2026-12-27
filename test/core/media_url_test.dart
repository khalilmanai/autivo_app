import 'package:autivo/core/config/api_config.dart';
import 'package:autivo/core/utils/media_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final apiUri = Uri.parse(ApiConfig.baseUrl);
  final apiOrigin = '${apiUri.scheme}://${apiUri.host}:${apiUri.port}';

  test('resolves server-relative image paths against the API host', () {
    expect(
      resolveMediaUrl('/images/cars/car-1.jpg'),
      '$apiOrigin/images/cars/car-1.jpg',
    );
    expect(
      resolveMediaUrl('images/cars/car-1.jpg'),
      '$apiOrigin/images/cars/car-1.jpg',
    );
    expect(
      resolveMediaUrl('/images/avatars/avatar-1.jpg'),
      '$apiOrigin/images/avatars/avatar-1.jpg',
    );
  });

  test('rewrites loopback image hosts for the current device', () {
    expect(
      resolveMediaUrl('http://localhost:5000/images/cars/car-1.jpg'),
      '$apiOrigin/images/cars/car-1.jpg',
    );
  });

  test('preserves public absolute image URLs and rejects empty values', () {
    const publicUrl = 'https://cdn.example.com/cars/car-1.jpg';
    expect(resolveMediaUrl(publicUrl), publicUrl);
    expect(resolveMediaUrl(' '), isNull);
  });
}
