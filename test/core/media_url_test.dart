import 'package:autivo/core/config/api_config.dart';
import 'package:autivo/core/utils/media_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const apiBaseUrl = 'http://10.0.2.2:5000/api/v1';
  late String originalApiBaseUrl;

  setUp(() {
    originalApiBaseUrl = ApiConfig.baseUrl;
    ApiConfig.baseUrl = apiBaseUrl;
  });

  tearDown(() {
    ApiConfig.baseUrl = originalApiBaseUrl;
  });

  test('resolves server-relative image paths against the API host', () {
    expect(
      resolveMediaUrl('/images/cars/car-1.jpg'),
      'http://10.0.2.2:5000/images/cars/car-1.jpg',
    );
    expect(
      resolveMediaUrl('images/cars/car-1.jpg'),
      'http://10.0.2.2:5000/images/cars/car-1.jpg',
    );
    expect(
      resolveMediaUrl('/images/avatars/avatar-1.jpg'),
      'http://10.0.2.2:5000/images/avatars/avatar-1.jpg',
    );
  });

  test('rewrites loopback image hosts for the current device', () {
    expect(
      resolveMediaUrl('http://localhost:5000/images/cars/car-1.jpg'),
      'http://10.0.2.2:5000/images/cars/car-1.jpg',
    );
  });

  test('preserves public absolute image URLs and rejects empty values', () {
    const publicUrl = 'https://cdn.example.com/cars/car-1.jpg';
    expect(resolveMediaUrl(publicUrl), publicUrl);
    expect(resolveMediaUrl(' '), isNull);
  });
}
